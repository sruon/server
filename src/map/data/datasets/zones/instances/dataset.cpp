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
#include <tuple>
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

auto pickPlaced(const InstanceData& instance, const std::vector<InstanceEntityData>& listed, const Mobs& mobs) -> std::vector<MobSpawnData>
{
    return pick(
        instance,
        listed,
        mobs.Spawns,
        [](const MobSpawnData& spawn)
        {
            return spawn.Placed && !spawn.TemplateName.empty();
        });
}

} // namespace

auto pickMobs(const InstanceData& instance, const Mobs& mobs) -> std::vector<MobSpawnData>
{
    auto picked = pickPlaced(instance, instance.Mobs, mobs);

    const auto alone = picked.size();
    for (const auto& [group, listed] : instance.Groups)
    {
        for (auto& spawn : pickPlaced(instance, listed, mobs))
        {
            const auto found = std::ranges::find(picked, spawn.Id, &MobSpawnData::Id);
            if (std::distance(picked.begin(), found) < static_cast<std::ptrdiff_t>(alone))
            {
                throw std::runtime_error(fmt::format("instance '{}' lists mob {} in mobs and in group '{}'", instance.Name, spawn.Id, group));
            }

            // Groups can share mobs.
            if (found == picked.end())
            {
                picked.emplace_back(std::move(spawn));
            }
        }
    }

    return picked;
}

auto pickGroups(const InstanceData& instance, const Mobs& mobs) -> std::map<std::string, std::vector<uint32>>
{
    std::map<std::string, std::vector<uint32>> groups;
    for (const auto& [group, listed] : instance.Groups)
    {
        for (const auto& spawn : pickPlaced(instance, listed, mobs))
        {
            groups[group].emplace_back(spawn.Id);
        }
    }

    return groups;
}

auto pickNpcs(const InstanceData& instance, const Npcs& npcs) -> Npcs
{
    auto picked = pick(
        instance,
        instance.Npcs,
        npcs,
        [](const NpcData&)
        {
            return true;
        });

    for (const auto& [name, isOpen] : instance.Doors)
    {
        const auto doors = pick(
            instance,
            std::vector{ InstanceEntityData{ .Name = name, .Ids = {} } },
            npcs,
            [](const NpcData& npc)
            {
                return npc.DoorId.has_value();
            });

        for (auto door : doors)
        {
            door.Animation = [&]
            {
                if (isOpen)
                {
                    return xi::Animation::OpenDoor;
                }

                return xi::Animation::CloseDoor;
            }();

            picked.emplace_back(std::move(door));
        }
    }

    return picked;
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

constexpr uint32           kDefaultConfirm = 4;
constexpr std::string_view kDefaultClosed  = "nothing_out_of_ordinary";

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
    const auto type   = yaml::resolveEnum(source.type);
    const auto levels = source.levels.value_or(std::vector<uint8>{});

    const auto isQueue = type == xi::InstanceEntranceType::Queue;
    if (isQueue && (!source.options || levels.size() > 2))
    {
        throw std::runtime_error(fmt::format("entrance '{}' is a queue, which needs options and at most two levels", name));
    }

    if (!isQueue && (source.enter || source.options || source.levels))
    {
        throw std::runtime_error(fmt::format("entrance '{}' sets enter, options or levels, which only a queue has", name));
    }

    if (!isQueue && !source.member)
    {
        throw std::runtime_error(fmt::format("entrance '{}' has no event for the other members", name));
    }

    // Every queue has its events in the same order.
    const auto queueEvent = [&](const uint16 offset) -> uint16
    {
        if (!isQueue)
        {
            return 0;
        }

        return static_cast<uint16>(source.event + offset);
    };

    return {
        .Name        = name,
        .Zone        = yaml::resolveEnum(source.zone),
        .Npc         = source.npc,
        .Type        = type,
        .Event       = source.event,
        .Confirm     = source.confirm.value_or(kDefaultConfirm),
        .EnterEvent  = source.enter.value_or(queueEvent(4)),
        .MemberEvent = source.member.value_or(queueEvent(1)),
        .Area        = source.area.value_or(0),
        .ReadyStatus = source.ready_status,
        .Options     = source.options.value_or(uint8{ 0 }),
        .Levels      = levels,
        .Closed      = source.closed.value_or(std::string{ kDefaultClosed }),
    };
}

// What the exit of an instance leaves out is as in the exit of the file.
auto mergeExit(const wire::Exit& file, const wire::Exit& own) -> wire::Exit
{
    const auto pick = [](const auto& first, const auto& second)
    {
        if (first)
        {
            return first;
        }

        return second;
    };

    return {
        .zone           = pick(own.zone, file.zone),
        .event          = pick(own.event, file.event),
        .cutscene       = pick(own.cutscene, file.cutscene),
        .manual_release = pick(own.manual_release, file.manual_release),
        .at             = pick(own.at, file.at),
        .win            = pick(own.win, file.win),
        .fail           = pick(own.fail, file.fail),
    };
}

auto convertOutcome(const wire::Exit& exit, const std::optional<wire::Outcome>& source, const std::string_view context) -> InstanceOutcomeData
{
    const auto outcome = source.value_or(wire::Outcome{ .event = exit.event });

    return {
        .Event         = outcome.event,
        .Cutscene      = exit.cutscene.value_or(false),
        .ManualRelease = exit.manual_release.value_or(false),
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

auto convertInstance(const std::string& name, const wire::Instance& source, const wire::Exit& fileExit, const std::vector<InstanceEntranceData>& entrances) -> InstanceData
{
    const auto context = fmt::format("instance '{}'", name);

    if (source.time_limit == 0)
    {
        throw std::runtime_error(fmt::format("{} has no time limit", context));
    }

    if (source.slot && source.args)
    {
        throw std::runtime_error(fmt::format("{} sets both slot and args", context));
    }

    if (source.slot && (*source.slot == 0 || *source.slot > 15))
    {
        throw std::runtime_error(fmt::format("{} has slot {}, outside 1-15", context, *source.slot));
    }

    if (source.alliance && !source.entrance)
    {
        throw std::runtime_error(fmt::format("{} sets alliance without an entrance", context));
    }

    if (source.traded && !source.entrance)
    {
        throw std::runtime_error(fmt::format("{} sets traded without an entrance", context));
    }

    if (source.min_players && !source.entrance)
    {
        throw std::runtime_error(fmt::format("{} sets min_players without an entrance", context));
    }

    const auto exit     = mergeExit(fileExit, source.exit.value_or(wire::Exit{}));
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

    const auto music = source.music.value_or(wire::Music{});

    std::map<std::string, std::vector<InstanceEntityData>> groups;
    for (const auto& [group, entities] : source.groups.value_or(std::map<std::string, std::vector<wire::Entity>>{}))
    {
        groups.emplace(group, convertEntities(entities, name));
    }

    const auto requirement = [&]() -> Maybe<InstanceRequirementData>
    {
        if (!source.needs)
        {
            return std::nullopt;
        }

        return InstanceRequirementData{
            .KeyItem    = yaml::resolveEnum(source.needs->key_item),
            .Consume    = source.needs->consume.value_or(true),
            .LeaderOnly = source.needs->leader_only.value_or(false),
        };
    }();

    std::map<std::string, bool> doors;
    const auto                  addDoors = [&](const std::optional<std::vector<std::string>>& names, const bool isOpen)
    {
        for (const auto& door : names.value_or(std::vector<std::string>{}))
        {
            if (!doors.emplace(door, isOpen).second)
            {
                throw std::runtime_error(fmt::format("{} lists door '{}' twice", context, door));
            }
        }
    };

    const auto listedDoors = source.doors.value_or(wire::Doors{});
    addDoors(listedDoors.open, true);
    addDoors(listedDoors.shut, false);

    std::map<std::string, position_t> warps;
    for (const auto& [warp, at] : source.warps.value_or(std::map<std::string, std::vector<float>>{}))
    {
        warps.emplace(warp, shared::toPosition(at, fmt::format("{} warp '{}'", context, warp)));
    }

    std::map<std::string, std::vector<position_t>> places;
    for (const auto& [name, list] : source.places.value_or(std::map<std::string, std::vector<std::vector<float>>>{}))
    {
        auto& positions = places[name];
        for (const auto& at : list)
        {
            positions.emplace_back(shared::toPosition(at, fmt::format("{} places '{}'", context, name)));
        }
    }

    return {
        .Name       = name,
        .Entrance   = source.entrance.value_or(std::string{}),
        .Slot       = source.slot.value_or(uint8{ 0 }),
        .ClientId   = source.client_id.value_or(uint16{ 0 }),
        .Args       = source.args.value_or(std::vector<uint32>{}),
        .Requires   = requirement,
        .Traded     = source.traded.value_or(false),
        .Alliance   = source.alliance.value_or(false),
        .MinLevel   = source.min_level.value_or(uint8{ 0 }),
        .MinPlayers = source.min_players.value_or(uint8{ 1 }),
        .Shared     = source.shared.value_or(uint8{ 0 }),
        .Overlay    = yaml::resolveEnum(source.overlay),
        .TimeLimit  = source.time_limit,
        .Start      = shared::toPosition(source.start, context),
        .Win        = convertOutcome(exit, exit.win, context),
        .Fail       = convertOutcome(exit, exit.fail, context),
        .Exit       = { .Zone = exitZone, .At = shared::toPosition(exit.at, context) },
        .Assault    = convertAssault(source.assault, context),
        .Music      = {
            .Day         = music.day,
            .Night       = music.night,
            .BattleSolo  = music.battle_solo,
            .BattleParty = music.battle_party,
        },
        .Mobs   = convertEntities(source.mobs, name),
        .Npcs   = convertEntities(source.npcs, name),
        .Doors  = std::move(doors),
        .Groups = std::move(groups),
        .Warps  = std::move(warps),
        .Places = std::move(places),
    };
}

// The menu can only tell instances apart by their slot, or by the number the client has for them.
void verifySlots(const Instances& instances)
{
    std::set<std::tuple<std::string, uint8, uint16>> slots;
    for (const auto& instance : instances.Records)
    {
        // every assault uses the same slot, the orders tell them apart
        const auto exempt = instance.Assault.has_value() || instance.Entrance.empty();
        if (!exempt && !slots.emplace(instance.Entrance, instance.Slot, instance.ClientId).second)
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
        records.Records.emplace_back(convertInstance(name, source, document.exit.value_or(wire::Exit{}), records.Entrances));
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

        std::vector<const std::vector<InstanceEntityData>*> lists{ &instance.Mobs, &instance.Npcs };
        for (const auto& [group, entities] : instance.Groups)
        {
            lists.emplace_back(&entities);
        }

        for (const auto* entities : lists)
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
