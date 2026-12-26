/*
===========================================================================

  Copyright (c) 2010-2015 Darkstar Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#include "instanceutils.h"

#include "ai/ai_container.h"
#include "common/database.h"
#include "common/logging.h"
#include "common/types/hash_map.h"
#include "data/loader.h"
#include "entities/char_entity.h"
#include "entities/mob_entity.h"
#include "entities/npc_entity.h"
#include "instance.h"
#include "itemutils.h"
#include "lua/luautils.h"
#include "mobutils.h"
#include "zone.h"
#include "zoneutils.h"

#include <algorithm>
#include <deque>
#include <exception>
#include <filesystem>
#include <stdexcept>

namespace instanceutils
{

namespace
{

HashMap<xi::ZoneId, xi::data::Instances>                  catalog;
HashMap<xi::ZoneId, HashMap<std::string, InstanceRecord>> records;
HashMap<xi::ZoneId, HashMap<std::string, std::string>>    scriptPaths;
std::deque<InstanceRequest>                               requests;

auto zoneName(const xi::ZoneId zoneId) -> std::string
{
    if (auto* PZone = zoneutils::GetZone(zoneId))
    {
        return PZone->getName();
    }

    const auto rset = db::preparedStmt("SELECT name FROM zone_settings WHERE zoneid = ? LIMIT 1", zoneId);
    if (rset && rset->rowsCount() && rset->next())
    {
        return rset->get<std::string>("name");
    }

    return {};
}

void checkItems(const xi::ZoneId zoneId, const std::string& instance, const std::vector<xi::data::LootRollData>& rolls)
{
    const auto check = [&](const std::string& item)
    {
        if (item != "nothing" && !xi::items::lookupIdByName(item))
        {
            ShowCriticalFmt("{} is not valid: instance '{}' names unknown or ambiguous item '{}'", xi::data::zoneFilePath(zoneId, "instances"), instance, item);
            std::exit(-1);
        }
    };

    for (const auto& roll : rolls)
    {
        if (roll.OneOf.empty())
        {
            check(roll.Item);
        }

        for (const auto& [item, weight] : roll.OneOf)
        {
            check(item);
        }
    }
}

// A script nothing uses would go unnoticed.
void checkScripts(const xi::ZoneId zoneId, const xi::data::Instances& instances)
{
    const auto directory = fmt::format("./scripts/instances/{}", zoneName(zoneId));
    if (!std::filesystem::is_directory(directory))
    {
        return;
    }

    for (const auto& entry : std::filesystem::directory_iterator(directory))
    {
        if (!std::ranges::contains(instances.Records, entry.path().stem().string(), &xi::data::InstanceData::Name))
        {
            ShowCriticalFmt("{} is not valid: it has no instance for {}", xi::data::zoneFilePath(zoneId, "instances"), entry.path().generic_string());
            std::exit(-1);
        }
    }
}

auto findRecord(const xi::ZoneId zoneId, const std::string& name) -> const InstanceRecord*
{
    const auto zoneRecords = records.find(zoneId);
    if (zoneRecords == records.end())
    {
        return nullptr;
    }

    const auto record = zoneRecords->second.find(name);
    if (record == zoneRecords->second.end())
    {
        return nullptr;
    }

    return &record->second;
}

auto makeRecord(const xi::ZoneId zoneId, const xi::data::InstanceData& instance, const xi::data::Mobs& mobs, const xi::data::Npcs& npcs) -> InstanceRecord
{
    try
    {
        const auto entrance = [&]() -> Maybe<xi::data::InstanceEntranceData>
        {
            const auto& entrances = GetCatalog(zoneId)->Entrances;
            const auto  found     = std::ranges::find(entrances, instance.Entrance, &xi::data::InstanceEntranceData::Name);
            if (found == entrances.end())
            {
                return std::nullopt;
            }

            return *found;
        }();

        InstanceRecord record{
            .Data       = instance,
            .ScriptPath = GetScriptPath(zoneId, instance.Name),
            .Entrance   = entrance,
            .Mobs       = xi::data::pickMobs(instance, mobs),
            .Npcs       = xi::data::pickNpcs(instance, npcs),
            .Groups     = xi::data::pickGroups(instance, mobs),
        };

        if (const auto mistake = luautils::FindInstanceMistake(zoneId, record); !mistake.empty())
        {
            ShowCriticalFmt("{} is not valid: {}", record.ScriptPath, mistake);
            std::exit(-1);
        }

        const auto& templates = mobutils::GetTemplates(zoneId);
        const auto* PZone     = zoneutils::GetZone(zoneId);
        for (const auto& spawn : record.Mobs)
        {
            if (!templates.contains(spawn.TemplateName))
            {
                throw std::runtime_error(fmt::format("instance '{}' takes mob {}, but the zone has no template '{}'", instance.Name, spawn.Id, spawn.TemplateName));
            }

            for (const auto& region : spawn.Regions)
            {
                if (!PZone->roamRegion(region))
                {
                    throw std::runtime_error(fmt::format("instance '{}' takes mob {}, but the zone has no region '{}'", instance.Name, spawn.Id, region));
                }
            }
        }

        for (const auto& npc : record.Npcs)
        {
            if (npc.Elevator)
            {
                throw std::runtime_error(fmt::format("instance '{}' takes NPC {}, which is part of an elevator", instance.Name, npc.Id));
            }
        }

        return record;
    }
    catch (const std::exception& error)
    {
        ShowCriticalFmt("{} is not valid: {}", xi::data::zoneFilePath(zoneId, "instances"), error.what());
        std::exit(-1);
    }
}

void createInstance(CZone* PZone, const InstanceRecord& record, std::map<std::string, uint32> settings, CCharEntity* PRequester)
{
    TracyZoneScoped;

    auto* PInstance = PZone->createInstance(record, std::move(settings));

    zoneutils::InsertInstanceEntities(PInstance, record);

    // Cache every entity script before running any handler.
    // Entities may rely on one another.
    PInstance->ForEachMob(
        [](CMobEntity* PMob)
        {
            luautils::OnEntityLoad(PMob);
        });

    PInstance->ForEachNpc(
        [](CNpcEntity* PNpc)
        {
            luautils::OnEntityLoad(PNpc);
        });

    PInstance->ForEachMob(
        [](CMobEntity* PMob)
        {
            mobutils::RunInitScripts(PMob);
        });

    PInstance->ForEachNpc(
        [](CNpcEntity* PNpc)
        {
            luautils::OnNpcSpawn(PNpc);
        });

    luautils::OnInstanceCreated(PInstance, PRequester);

    PInstance->ForEachMob(
        [&](CMobEntity* PMob)
        {
            if (PMob->m_SpawnType == xi::SpawnType::Normal && !PMob->PAI->IsSpawned() && !PInstance->inGroup(PMob->id))
            {
                PMob->m_AllowRespawn = PMob->m_RespawnTime > 0s;
                PMob->Spawn();
            }
        });

    luautils::OnInstanceReady(PRequester, PInstance);
}

} // namespace

void LoadCatalog()
{
    TracyZoneScoped;

    for (const auto& [name, zoneId] : xi::data::EnumTraits<xi::ZoneId>::kEntries)
    {
        auto instances = xi::data::loadZoneFile<xi::data::datasets::zones::instances::Dataset>(zoneId);
        if (!instances)
        {
            continue;
        }

        for (const auto& entrance : instances->Entrances)
        {
            const auto npcs = xi::data::loadZoneFile<xi::data::datasets::zones::npcs::Dataset>(entrance.Zone).value_or(xi::data::Npcs{});
            if (!std::ranges::contains(npcs, entrance.Npc, &xi::data::NpcData::Script))
            {
                ShowCriticalFmt("{} is not valid: entrance '{}' names NPC '{}', which is not in {}", xi::data::zoneFilePath(zoneId, "instances"), entrance.Name, entrance.Npc, xi::data::zoneFilePath(entrance.Zone, "npcs"));
                std::exit(-1);
            }
        }

        for (const auto& instance : instances->Records)
        {
            if (instance.Assault)
            {
                checkItems(zoneId, instance.Name, instance.Assault->Appraisal);
                checkItems(zoneId, instance.Name, instance.Assault->Bonus);
            }
        }

        catalog.emplace(zoneId, std::move(*instances));
    }

    // An NPC that leads to several zones is listed in each of them.
    for (const auto& [zoneId, instances] : catalog)
    {
        for (const auto& entrance : instances.Entrances)
        {
            const auto differs = [&](const InstanceEntrance& other)
            {
                return !(other.Data == entrance);
            };

            if (std::ranges::any_of(GetEntrances(entrance.Zone, entrance.Npc), differs))
            {
                ShowCriticalFmt("{} is not valid: entrance '{}' differs from the one another zone has for NPC '{}'", xi::data::zoneFilePath(zoneId, "instances"), entrance.Name, entrance.Npc);
                std::exit(-1);
            }
        }
    }
}

auto GetCatalog(const xi::ZoneId zoneId) -> const xi::data::Instances*
{
    const auto instances = catalog.find(zoneId);
    if (instances == catalog.end())
    {
        return nullptr;
    }

    return &instances->second;
}

auto GetEntrances(const xi::ZoneId zoneId, const std::string& npc) -> std::vector<InstanceEntrance>
{
    std::vector<InstanceEntrance> entrances;
    for (const auto& [destination, instances] : catalog)
    {
        for (const auto& entrance : instances.Entrances)
        {
            if (entrance.Zone == zoneId && entrance.Npc == npc)
            {
                entrances.push_back({ .Destination = destination, .Data = entrance, .Instances = instances.Records });
            }
        }
    }

    return entrances;
}

auto GetExit(const xi::ZoneId zoneId, const xi::ZoneId previousZone) -> xi::data::InstanceExitData
{
    const auto* instances = GetCatalog(zoneId);
    if (!instances || instances->Records.empty())
    {
        return { .Zone = previousZone };
    }

    for (const auto& instance : instances->Records)
    {
        if (instance.Exit.Zone == previousZone)
        {
            return instance.Exit;
        }
    }

    return instances->Records.front().Exit;
}

void LoadZone(const xi::ZoneId zoneId, const xi::data::Mobs& mobs, const xi::data::Npcs& npcs)
{
    TracyZoneScoped;

    const auto* instances = GetCatalog(zoneId);
    if (!instances)
    {
        return;
    }

    checkScripts(zoneId, *instances);

    for (const auto& instance : instances->Records)
    {
        if (instance.Overlay == xi::ZoneOverlay::None)
        {
            records[zoneId].emplace(instance.Name, makeRecord(zoneId, instance, mobs, npcs));
            continue;
        }

        const auto overlayMobs = xi::data::loadZoneFile<xi::data::datasets::zones::mobs::Dataset>(zoneId, instance.Overlay);
        const auto overlayNpcs = xi::data::loadZoneFile<xi::data::datasets::zones::npcs::Dataset>(zoneId, instance.Overlay);
        if (!overlayMobs && !overlayNpcs)
        {
            ShowCriticalFmt("{} is not valid: instance '{}' uses overlay '{}', which has no mobs.yaml or npcs.yaml", xi::data::zoneFilePath(zoneId, "instances"), instance.Name, xi::data::EnumTraits<xi::ZoneOverlay>::toName(instance.Overlay));
            std::exit(-1);
        }

        records[zoneId].emplace(instance.Name, makeRecord(zoneId, instance, overlayMobs.value_or(xi::data::Mobs{}), overlayNpcs.value_or(xi::data::Npcs{})));
    }
}

auto GetScriptPath(const xi::ZoneId zoneId, const std::string& name) -> std::string
{
    auto& zonePaths = scriptPaths[zoneId];
    if (const auto found = zonePaths.find(name); found != zonePaths.end())
    {
        return found->second;
    }

    const auto path = fmt::format("./scripts/instances/{}/{}.lua", zoneName(zoneId), name);

    if (std::filesystem::exists(path))
    {
        luautils::LoadLuaObjectFromFile(path);
    }

    return zonePaths.emplace(name, path).first->second;
}

void RequestInstance(const xi::ZoneId zoneId, const std::string& name, std::map<std::string, uint32> settings, const uint8 players, CCharEntity* PRequester)
{
    // Asking again before the first request is served would start a second run.
    if (std::ranges::contains(requests, PRequester->id, &InstanceRequest::CharId))
    {
        return;
    }

    requests.push_back({ .CharId = PRequester->id, .ZoneId = zoneId, .Name = name, .Settings = std::move(settings), .Players = players });
}

// NOTE: This used to be multithreaded, but was starting to cause problems with repeated loading
//       and loading in quick succession, so we've swapped it out for a queue which services a
//       single request at the end of every tick.
// TODO: Make this multithreaded and not blocking the main tick loop
auto CheckInstance(Scheduler& scheduler, MapConfig config) -> Task<void>
{
    if (requests.empty())
    {
        co_return;
    }

    const auto request = requests.front();

    // An instance needs its zone loaded.
    const bool zoneReady = co_await zoneutils::IsZoneReady(scheduler, config, request.ZoneId);
    if (!zoneReady)
    {
        co_return;
    }

    requests.pop_front();

    // Looked up after waiting, they may have logged out by now.
    auto* PRequester = zoneutils::GetChar(request.CharId);
    if (!PRequester)
    {
        ShowInfoFmt("CheckInstance: character {} left before instance '{}' was ready", request.CharId, request.Name);
        co_return;
    }

    auto*       PZone  = zoneutils::GetZone(request.ZoneId);
    const auto* record = findRecord(request.ZoneId, request.Name);
    if (!PZone || !record)
    {
        ShowErrorFmt("CheckInstance: zone {} is not loaded or has no instance '{}'", static_cast<uint16>(request.ZoneId), request.Name);
        luautils::OnInstanceReady(PRequester, nullptr);
        co_return;
    }

    if (auto* PInstance = PZone->findOpenInstance(*record, request.Settings, request.Players))
    {
        luautils::OnInstanceReady(PRequester, PInstance);
        co_return;
    }

    createInstance(PZone, *record, request.Settings, PRequester);
}

}; // namespace instanceutils
