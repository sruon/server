/*
===========================================================================

  Copyright (c) 2026 LandSandBoat Dev Teams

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

#include "data/datasets/zones/instances/dataset.h"

#include "data/datasets/zones/instances/yaml.h"
#include "data/shared_types/loot_rolls/dataset.h"
#include "data/shared_types/position.h"
#include "data/yaml/enum_token.h"
#include "data/yaml/read.h"

#include <fmt/format.h>

#include <algorithm>
#include <map>
#include <set>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <variant>
#include <vector>

namespace xi::data
{

namespace
{

template <class Entity, class Usable>
auto pick(const InstanceData& instance, const std::vector<InstanceEntityData>& listed, const std::vector<Entity>& entities, Usable&& usable) -> std::vector<Entity>
{
    std::vector<Entity> picked;
    for (const auto& entry : listed)
    {
        size_t matches = 0;
        for (const auto& entity : entities)
        {
            if (entity.Script != entry.Name || !usable(entity) || (!entry.Ids.empty() && !std::ranges::contains(entry.Ids, entity.Id)))
            {
                continue;
            }

            picked.emplace_back(entity);
            ++matches;
        }

        if (matches == 0 || (!entry.Ids.empty() && matches != entry.Ids.size()))
        {
            throw std::runtime_error(fmt::format("instance '{}' lists '{}', matches found: {}", instance.Name, entry.Name, matches));
        }
    }

    return picked;
}

} // namespace

auto pickMobs(const InstanceData& instance, const Mobs& mobs) -> std::vector<MobSpawnData>
{
    return pick(
        instance,
        instance.Mobs,
        mobs.Spawns,
        [](const MobSpawnData& spawn)
        {
            return spawn.Placed && !spawn.TemplateName.empty();
        });
}

auto pickNpcs(const InstanceData& instance, const Npcs& npcs) -> Npcs
{
    return pick(
        instance,
        instance.Npcs,
        npcs,
        [](const NpcData&)
        {
            return true;
        });
}

} // namespace xi::data

namespace xi::data::datasets::zones::instances
{

namespace
{

auto convertEntities(const wire::Entities& source, const std::string_view instance) -> std::vector<InstanceEntityData>
{
    std::vector<InstanceEntityData> entities;

    const auto add = [&](const std::string& name, const std::vector<uint32>& ids)
    {
        if (std::ranges::contains(entities, name, &InstanceEntityData::Name))
        {
            throw std::runtime_error(fmt::format("instance '{}' lists '{}' twice", instance, name));
        }

        entities.emplace_back(name, ids);
    };

    for (const auto& entry : source.value_or(std::vector<wire::Entity>{}))
    {
        if (const auto* name = std::get_if<std::string>(&entry))
        {
            add(*name, {});
            continue;
        }

        for (const auto& [name, ids] : std::get<std::map<std::string, std::vector<uint32>>>(entry))
        {
            if (ids.empty())
            {
                throw std::runtime_error(fmt::format("instance '{}' lists no ids for '{}'", instance, name));
            }

            add(name, ids);
        }
    }

    return entities;
}

constexpr uint32 kDefaultConfirm = 4;

auto toMaybePosition(const std::optional<std::vector<float>>& source, const std::string_view context) -> Maybe<position_t>
{
    if (!source)
    {
        return std::nullopt;
    }

    return shared::toPosition(source, context);
}

auto convertEntrance(const std::string& name, const wire::Entrance& source) -> InstanceEntranceData
{
    return {
        .Name        = name,
        .Zone        = yaml::resolveEnum(source.zone),
        .Npc         = source.npc,
        .Event       = source.event,
        .Confirm     = source.confirm.value_or(kDefaultConfirm),
        .MemberEvent = source.member,
        .Area        = source.area,
        .ReadyStatus = source.ready_status,
    };
}

auto convertOutcome(const std::optional<wire::Outcome>& source, const std::string_view context) -> InstanceOutcomeData
{
    const auto outcome = source.value_or(wire::Outcome{});

    return {
        .Event         = outcome.event,
        .Cutscene      = outcome.cutscene.value_or(false),
        .ManualRelease = outcome.manual_release.value_or(false),
        .Progress      = outcome.progress,
        .At            = toMaybePosition(outcome.at, context),
    };
}

auto convertGrid(const std::string& source, const std::string_view context) -> std::pair<uint8, uint8>
{
    const auto isDigit = [](const char character)
    {
        return character >= '0' && character <= '9';
    };

    const auto letter = source.size() >= 3 && source.size() <= 4 && source[0] >= 'A' && source[0] <= 'P' && source[1] == '-';
    const auto valid  = letter && std::ranges::all_of(source.substr(2), isDigit);
    if (!valid)
    {
        throw std::runtime_error(fmt::format("{} has release_grid '{}', which is not a map grid such as F-9", context, source));
    }

    return { static_cast<uint8>(source[0] - 'A'), static_cast<uint8>(std::stoi(source.substr(2))) };
}

auto convertAssault(const std::optional<wire::Assault>& source, const std::string_view context) -> Maybe<InstanceAssaultData>
{
    if (!source)
    {
        return std::nullopt;
    }

    const auto loot = source->loot.value_or(wire::Assault::Loot{});

    return InstanceAssaultData{
        .Mission        = yaml::resolveEnum(source->mission),
        .SuggestedLevel = source->suggested_level.value_or(0),
        .Points         = source->points.value_or(0),
        .ReleaseGrid    = convertGrid(source->release_grid.value_or("A-0"), context),
        .RuneOfRelease  = toMaybePosition(source->rune_of_release, context),
        .AncientLockbox = toMaybePosition(source->ancient_lockbox, context),
        .Appraisal      = shared::toLootRolls(loot.appraisal.value_or(std::vector<shared::LootRoll>{}), context),
        .Bonus          = shared::toLootRolls(loot.bonus.value_or(std::vector<shared::LootRoll>{}), context),
    };
}

auto convertInstance(const std::string& name, const wire::Instance& source, const std::vector<InstanceEntranceData>& entrances) -> InstanceData
{
    const auto context = fmt::format("instance '{}'", name);

    if (source.time_limit == 0)
    {
        throw std::runtime_error(fmt::format("{} has no time limit", context));
    }

    const auto kind = yaml::resolveEnum(source.kind);
    if (kind == xi::InstanceKind::Assault && !source.assault)
    {
        throw std::runtime_error(fmt::format("{} is an assault without an assault block", context));
    }

    if (source.slot && source.args)
    {
        throw std::runtime_error(fmt::format("{} sets both slot and args", context));
    }

    if (source.slot && (*source.slot == 0 || *source.slot > 15))
    {
        throw std::runtime_error(fmt::format("{} has slot {}, outside 1-15", context, *source.slot));
    }

    const auto exit     = source.exit.value_or(wire::Exit{});
    const auto exitZone = [&]() -> xi::ZoneId
    {
        const auto entrance = std::ranges::find(entrances, source.entrance.value_or(std::string{}), &InstanceEntranceData::Name);
        if (source.entrance && entrance == entrances.end())
        {
            throw std::runtime_error(fmt::format("{} uses entrance '{}', which is not listed", context, *source.entrance));
        }

        if (exit.zone)
        {
            return yaml::resolveEnum(*exit.zone);
        }

        if (entrance == entrances.end())
        {
            throw std::runtime_error(fmt::format("{} needs an exit zone, as it has no entrance", context));
        }

        return entrance->Zone;
    }();

    const auto outcome = source.outcome.value_or(wire::Outcomes{});
    if (outcome.fail && outcome.fail->progress)
    {
        throw std::runtime_error(fmt::format("{} fails on progress, only a win can", context));
    }

    const auto music = source.music.value_or(wire::Music{});

    return {
        .Name      = name,
        .Kind      = kind,
        .Entrance  = source.entrance.value_or(std::string{}),
        .Slot      = source.slot.value_or(uint8{ 0 }),
        .Args      = source.args.value_or(std::vector<uint32>{}),
        .Overlay   = yaml::resolveEnum(source.overlay),
        .TimeLimit = source.time_limit,
        .Start     = shared::toPosition(source.start, context),
        .Win       = convertOutcome(outcome.win, context),
        .Fail      = convertOutcome(outcome.fail, context),
        .Exit      = { .Zone = exitZone, .At = shared::toPosition(exit.at, context) },
        .Assault   = convertAssault(source.assault, context),
        .Music     = {
            .Day         = music.day,
            .Night       = music.night,
            .BattleSolo  = music.battle_solo,
            .BattleParty = music.battle_party,
        },
        .Mobs = convertEntities(source.mobs, name),
        .Npcs = convertEntities(source.npcs, name),
    };
}

// The menu can only tell instances apart by their slot.
void verifySlots(const Instances& instances)
{
    std::set<std::pair<std::string, uint8>> slots;
    for (const auto& instance : instances.Records)
    {
        // every assault uses the same slot, the orders tell them apart
        const auto exempt = instance.Kind == xi::InstanceKind::Assault || instance.Entrance.empty();
        if (!exempt && !slots.emplace(instance.Entrance, instance.Slot).second)
        {
            throw std::runtime_error(fmt::format("instance '{}' shares slot {} of entrance '{}' with another", instance.Name, instance.Slot, instance.Entrance));
        }
    }
}

} // namespace

auto Dataset::decode(const std::string_view text) -> Records
{
    const auto document = yaml::read<YamlDocument>(text);

    Records records;

    for (const auto& [name, source] : document.entrances.value_or(std::map<std::string, wire::Entrance>{}))
    {
        records.Entrances.emplace_back(convertEntrance(name, source));
    }

    records.Records.reserve(document.instances.size());
    for (const auto& [name, source] : document.instances)
    {
        records.Records.emplace_back(convertInstance(name, source, records.Entrances));
    }

    verifySlots(records);

    return records;
}

void Dataset::verifyZone(const Records& records, const xi::ZoneId zoneId)
{
    for (const auto& instance : records.Records)
    {
        const auto expected = [&]
        {
            if (instance.Overlay != xi::ZoneOverlay::None)
            {
                return static_cast<uint32>(instance.Overlay);
            }

            return static_cast<uint32>(zoneId);
        }();

        for (const auto* entities : { &instance.Mobs, &instance.Npcs })
        {
            for (const auto& entity : *entities)
            {
                for (const auto id : entity.Ids)
                {
                    const auto owner = (id >> 12) & 0xFFF;
                    if (owner != expected)
                    {
                        throw std::runtime_error(fmt::format("instance '{}' lists {}, which belongs to zone {}, not {}", instance.Name, id, owner, expected));
                    }
                }
            }
        }
    }
}

} // namespace xi::data::datasets::zones::instances
