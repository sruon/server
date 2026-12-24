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

#include "data/enums/zone.h"
#include "data/enums/zone_overlay.h"
#include "map/data/datasets/zones/instances/dataset.h"
#include "map/data/loader.h"

#include <catch2/catch_test_macros.hpp>
#include <catch2/generators/catch_generators.hpp>
#include <fmt/format.h>

#include <algorithm>
#include <string>
#include <utility>

namespace
{

using InstancesDataset = xi::data::datasets::zones::instances::Dataset;
using MobsDataset      = xi::data::datasets::zones::mobs::Dataset;
using NpcsDataset      = xi::data::datasets::zones::npcs::Dataset;

auto findInstance(const xi::data::Instances& instances, const std::string& name) -> const xi::data::InstanceData&
{
    const auto found = std::ranges::find(instances.Records, name, &xi::data::InstanceData::Name);
    REQUIRE(found != instances.Records.end());
    return *found;
}

} // namespace

TEST_CASE("instances: settings", "[data][instance]")
{
    const auto instances = xi::data::loadZoneFile<InstancesDataset>(xi::ZoneId::NyzulIsle);
    REQUIRE(instances.has_value());

    const auto& darkness = findInstance(*instances, "path_of_darkness");
    CHECK(darkness.Kind == xi::InstanceKind::Mission);
    CHECK(darkness.Entrance == "runic_seal");
    CHECK(darkness.Slot == 2);
    CHECK(darkness.Exit.Zone == xi::ZoneId::AlzadaalUnderseaRuins);
    CHECK(darkness.Fail.Event == 1);
    CHECK_FALSE(darkness.Win.Event.has_value());
    CHECK(darkness.TimeLimit == 30);
    CHECK(darkness.Start.x == 500.0f);
    CHECK(darkness.Start.rotation == 192);
    CHECK(darkness.Music.Day == 143);

    CHECK_FALSE(findInstance(*instances, "nyzul_isle_investigation").Music.Day.has_value());
}

TEST_CASE("instances: names take every placed entity, ids take some", "[data][instance]")
{
    const auto instances = xi::data::loadZoneFile<InstancesDataset>(xi::ZoneId::Periqia);
    const auto mobs      = xi::data::loadZoneFile<MobsDataset>(xi::ZoneId::Periqia);
    const auto npcs      = xi::data::loadZoneFile<NpcsDataset>(xi::ZoneId::Periqia);
    REQUIRE((instances && mobs && npcs));

    const auto& seagull = findInstance(*instances, "seagull_grounded");
    const auto  picked  = xi::data::pickMobs(seagull, *mobs);
    CHECK(picked.size() == 18);
    CHECK(std::ranges::count(picked, "Periqia_Pugil", &xi::data::MobSpawnData::Script) == 5);
    CHECK(xi::data::pickNpcs(seagull, *npcs).size() == 16);
    CHECK(xi::data::pickMobs(findInstance(*instances, "requiem"), *mobs).size() == 23);
}

TEST_CASE("instances: every listed entity exists", "[data][instance]")
{
    for (const auto& [key, zoneId] : xi::data::EnumTraits<xi::ZoneId>::kEntries)
    {
        const auto instances = xi::data::loadZoneFile<InstancesDataset>(zoneId);
        if (!instances)
        {
            continue;
        }

        for (const auto& instance : instances->Records)
        {
            const auto mobs = xi::data::loadZoneFile<MobsDataset>(zoneId, instance.Overlay);
            const auto npcs = xi::data::loadZoneFile<NpcsDataset>(zoneId, instance.Overlay);
            INFO(key << " " << instance.Name);
            CHECK_NOTHROW(xi::data::pickMobs(instance, mobs.value_or(xi::data::Mobs{})));
            CHECK_NOTHROW(xi::data::pickNpcs(instance, npcs.value_or(xi::data::Npcs{})));
        }
    }
}

TEST_CASE("instances: every entrance has its NPC", "[data][instance]")
{
    for (const auto& [key, zoneId] : xi::data::EnumTraits<xi::ZoneId>::kEntries)
    {
        for (const auto& entrance : xi::data::loadZoneFile<InstancesDataset>(zoneId).value_or(xi::data::Instances{}).Entrances)
        {
            INFO(key << " " << entrance.Name);
            const auto npcs = xi::data::loadZoneFile<NpcsDataset>(entrance.Zone);
            REQUIRE(npcs.has_value());
            CHECK(std::ranges::contains(*npcs, entrance.Npc, &xi::data::NpcData::Script));
        }
    }
}

TEST_CASE("instances: assault settings", "[data][instance]")
{
    const auto instances = xi::data::loadZoneFile<InstancesDataset>(xi::ZoneId::Periqia);
    REQUIRE(instances.has_value());
    REQUIRE(instances->Entrances.size() == 1);

    const auto& entrance = instances->Entrances.front();
    CHECK(entrance.Zone == xi::ZoneId::CaedarvaMire);
    CHECK(entrance.Npc == "_273");
    CHECK(entrance.Confirm == 4);
    CHECK(entrance.Area == 3);
    CHECK_FALSE(entrance.ReadyStatus.has_value());

    const auto& requiem = findInstance(*instances, "requiem");
    CHECK(requiem.Win.Progress == 18);
    CHECK(requiem.Win.ManualRelease);
    REQUIRE(requiem.Assault.has_value());
    CHECK(requiem.Assault->Mission == xi::AssaultMission::Requiem);
    CHECK(requiem.Assault->ReleaseGrid == std::pair<uint8, uint8>{ 5, 9 });
    CHECK(requiem.Assault->Appraisal.size() == 1);
    CHECK(requiem.Assault->Bonus.size() == 3);
}

TEST_CASE("instances: rejects bad entrances and outcomes", "[data][instance]")
{
    // instance fields that make an otherwise valid instance invalid
    const auto [reason, fields] = GENERATE(table<std::string, std::string>({
        { "unknown entrance", "kind: mission, entrance: nowhere, slot: 1" },
        { "no exit", "kind: mission" },
        { "slot and args", "kind: mission, entrance: door, slot: 1, args: [1]" },
        { "slot too high", "kind: mission, entrance: door, slot: 16" },
        { "slot taken", "kind: mission, entrance: door, slot: 2" },
        { "assault without its block", "kind: assault, entrance: door, slot: 1" },
        { "bad grid", "kind: assault, entrance: door, slot: 1, assault: { mission: requiem, release_grid: F9 }" },
        { "failing on progress", "kind: mission, entrance: door, slot: 1, outcome: { fail: { progress: 1 } }" },
    }));

    INFO(reason);
    CHECK_THROWS(InstancesDataset::decode(fmt::format(R"(
entrances:
  door: {{ zone: caedarva_mire, npc: _273, event: 143, member: 147, area: 3 }}
instances:
  taken: {{ kind: mission, entrance: door, slot: 2, time_limit: 30, start: [1, 2, 3] }}
  tested: {{ {}, time_limit: 30, start: [1, 2, 3] }}
)",
                                                      fields)));
}

TEST_CASE("instances: rejects bad entries", "[data][instance]")
{
    CHECK_THROWS(InstancesDataset::decode(R"(
instances:
  twice:
    kind: mission
    exit: { zone: caedarva_mire }
    time_limit: 30
    start: [1, 2, 3]
    mobs: [Crab, Crab]
)"));

    CHECK_THROWS(InstancesDataset::decode(R"(
instances:
  no_ids:
    kind: mission
    exit: { zone: caedarva_mire }
    time_limit: 30
    start: [1, 2, 3]
    mobs:
      - Crab: []
)"));

    const auto unknown = InstancesDataset::decode(R"(
instances:
  unknown_name:
    kind: mission
    exit: { zone: caedarva_mire }
    time_limit: 30
    start: [1, 2, 3]
    mobs: [Crab]
)");
    CHECK_THROWS(xi::data::pickMobs(unknown.Records.front(), {}));

    CHECK_THROWS(InstancesDataset::decode(R"(
instances:
  no_time_limit:
    kind: mission
    exit: { zone: caedarva_mire }
    start: [1, 2, 3]
)"));

    CHECK_THROWS(InstancesDataset::decode(R"(
instances:
  zero_time_limit:
    kind: mission
    exit: { zone: caedarva_mire }
    time_limit: 0
    start: [1, 2, 3]
)"));
}

TEST_CASE("overlays: every one has a zone", "[data][instance]")
{
    size_t overlays = 0;
    for (const auto& [key, zoneId] : xi::data::EnumTraits<xi::ZoneId>::kEntries)
    {
        for (const auto overlay : xi::data::zoneOverlays(zoneId))
        {
            INFO(key << " " << xi::data::EnumTraits<xi::ZoneOverlay>::toName(overlay));
            const auto npcs = xi::data::loadZoneFile<NpcsDataset>(zoneId, overlay);
            REQUIRE(npcs.has_value());
            REQUIRE_FALSE(npcs->empty());
            CHECK(npcs->front().Id >> 12 == (0x1000 | static_cast<uint32>(overlay)));
            ++overlays;
        }
    }

    CHECK(overlays == xi::data::EnumTraits<xi::ZoneOverlay>::kEntries.size() - 1);
}

TEST_CASE("overlays: an instance reads the entities of its overlay", "[data][instance]")
{
    const auto  instances = InstancesDataset::decode(R"(
instances:
  sanitization_alpha:
    kind: mission
    exit: { zone: rolanberry_fields }
    overlay: sanitization_alpha
    time_limit: 30
    start: [1, 2, 3]
    mobs: [Bomb]
    npcs:
      - Lockbox
      - Triggered_Bomb: [20873364]
)");
    const auto& instance  = instances.Records.front();
    CHECK(instance.Overlay == xi::ZoneOverlay::SanitizationAlpha);
    CHECK_NOTHROW(InstancesDataset::verifyZone(instances, xi::ZoneId::EverbloomHollow));

    const auto npcs = xi::data::loadZoneFile<NpcsDataset>(xi::ZoneId::EverbloomHollow, instance.Overlay);
    REQUIRE(npcs.has_value());
    CHECK(xi::data::pickNpcs(instance, *npcs).size() == 2);

    // an overlay has no templates of its own, its spawns name the zone's
    const auto mobs = MobsDataset::decode(R"(
spawns:
  20873217: { template: Bomb, at: [1, 2, 3], level: [75, 75] }
)");
    CHECK(xi::data::pickMobs(instance, mobs).size() == 1);
}
