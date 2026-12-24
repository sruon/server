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

#pragma once

#include "common/cbasetypes.h"
#include "data/enums/assault_mission.h"
#include "data/enums/instance_kind.h"
#include "data/enums/zone.h"
#include "data/enums/zone_overlay.h"
#include "data/shared_types/loot_rolls/yaml.h"
#include "data/yaml/enum_token.h"
#include "data/yaml/schema_annotations.h"

#include <glaze/glaze.hpp>

#include <map>
#include <optional>
#include <string>
#include <variant>
#include <vector>

namespace xi::data::datasets::zones::instances::wire
{

// Every entity with this name.
// - Excaliace
//
// Only some of them.
// - Periqia_Pugil: [17006604, 17006605]
using Entity   = std::variant<std::string, std::map<std::string, std::vector<uint32>>>;
using Entities = std::optional<std::vector<Entity>>;

struct Music
{
    std::optional<uint16> day;
    std::optional<uint16> night;
    std::optional<uint16> battle_solo;
    std::optional<uint16> battle_party;
};

struct Entrance
{
    yaml::EnumToken<xi::ZoneId> zone;
    std::string                 npc;
    uint16                      event{};
    std::optional<uint32>       confirm;
    uint16                      member{};
    uint8                       area{};
    std::optional<uint32>       ready_status;
};

struct Outcome
{
    std::optional<uint16>             event;
    std::optional<bool>               cutscene;
    std::optional<bool>               manual_release;
    std::optional<uint32>             progress;
    std::optional<std::vector<float>> at;
};

struct Outcomes
{
    std::optional<Outcome> win;
    std::optional<Outcome> fail;
};

struct Exit
{
    std::optional<yaml::EnumToken<xi::ZoneId>> zone;
    std::optional<std::vector<float>>          at;
};

struct Assault
{
    struct Loot
    {
        std::optional<std::vector<shared::LootRoll>> appraisal;
        std::optional<std::vector<shared::LootRoll>> bonus;
    };

    yaml::EnumToken<xi::AssaultMission> mission;
    std::optional<uint8>                suggested_level;
    std::optional<uint16>               points;
    std::optional<std::string>          release_grid;
    std::optional<std::vector<float>>   rune_of_release;
    std::optional<std::vector<float>>   ancient_lockbox;
    std::optional<Loot>                 loot;
};

struct Instance
{
    yaml::EnumToken<xi::InstanceKind>               kind;
    std::optional<std::string>                      entrance;
    std::optional<uint8>                            slot;
    std::optional<std::vector<uint32>>              args;
    std::optional<yaml::EnumToken<xi::ZoneOverlay>> overlay;
    uint8                                           time_limit{};
    std::vector<float>                              start;
    std::optional<Outcomes>                         outcome;
    std::optional<Exit>                             exit;
    std::optional<Assault>                          assault;
    std::optional<Music>                            music;
    Entities                                        mobs;
    Entities                                        npcs;
};

struct Document
{
    std::optional<std::map<std::string, Entrance>> entrances;
    std::map<std::string, Instance>                instances;
};

} // namespace xi::data::datasets::zones::instances::wire

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Music>
{
    glz::schema day{ .description = "Background music by day." };
    glz::schema night{ .description = "Background music by night." };
    glz::schema battle_solo{ .description = "Battle music when fighting alone." };
    glz::schema battle_party{ .description = "Battle music when fighting in a party." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Entrance>
{
    glz::schema zone{ .description = "Zone the entrance is in." };
    glz::schema npc{ .description = "Script name of the NPC, as in that zone's npcs.yaml." };
    glz::schema event{ .description = "Event the leader gets from the NPC." };
    glz::schema confirm{ .description = "Option the client ends that event with once the party may go in. Omitted means 4." };
    glz::schema member{ .description = "Event the other party members get." };
    glz::schema area{ .description = "Number both events know the destination by." };
    glz::schema ready_status{ .description = "Set when the client asks for the result through event updates instead of waiting for the registration packet (0x0BF): the status that lets the party in." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Outcome>
{
    glz::schema event{ .description = "Event that plays before players leave. Omitted sends them out at once." };
    glz::schema cutscene{ .description = "Lock players in place during the event." };
    glz::schema manual_release{ .description = "Players stay until a script releases them." };
    glz::schema progress{ .description = "Progress that wins the instance. Omitted leaves it to a script." };
    glz::schema at{ .description = "Where players land in the exit zone after this outcome, when it differs from exit." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Outcomes>
{
    glz::schema win{ .description = "What happens when the instance is completed." };
    glz::schema fail{ .description = "What happens when it fails, runs out of time or everyone falls." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Exit>
{
    glz::schema zone{ .description = "Zone players leave to. Omitted means the entrance's." };
    glz::schema at{ .description = "Where they land, as x, y, z and optionally a facing of 0-255. Omitted leaves it to the zone's script." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Assault::Loot>
{
    glz::schema appraisal{ .description = "Unappraised items for whoever opens the lockbox." };
    glz::schema bonus{ .description = "Items that go to the treasure pool." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Assault>
{
    glz::schema mission{ .description = "Assault mission the orders are for." };
    glz::schema suggested_level{ .description = "Level shown at the entrance. A lower level cap gives no unappraised item." };
    glz::schema points{ .description = "Assault points for a win, before bonuses." };
    glz::schema release_grid{ .description = "Map grid the Rune of Release message names, such as F-9." };
    glz::schema rune_of_release{ .description = "Where the Rune of Release appears." };
    glz::schema ancient_lockbox{ .description = "Where the Ancient Lockbox appears." };
    glz::schema loot{ .description = "What the Ancient Lockbox holds." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Instance>
{
    glz::schema kind{ .description = "What kind of content this is. Instances of a kind share script hooks." };
    glz::schema entrance{ .description = "Key of the entrance players use. Omitted means a script starts it." };
    glz::schema slot{ .description = "Option in the entrance's menu.", .minimum = 1L, .maximum = 15L };
    glz::schema args{ .description = "Event parameters, for an entrance without a menu." };
    glz::schema overlay{ .description = "Entity list that replaces the zone's own, from the zone's overlays directory. Omitted means none." };
    glz::schema time_limit{ .description = "Minutes until the instance ends.", .minimum = 1L, .maximum = 255L };
    glz::schema start{ .description = "Where players arrive, as x, y, z and optionally a facing of 0-255." };
    glz::schema outcome{ .description = "How a run ends." };
    glz::schema exit{ .description = "Where players go when a run ends, and where they log in when their run is gone." };
    glz::schema assault{ .description = "Assault orders, points and rewards." };
    glz::schema music{ .description = "Music that replaces the zone's. Omitted slots keep the zone's music." };
    glz::schema mobs{ .description = "Mobs in this instance, by script name. A name takes every placed spawn in mobs.yaml with that name. List ids under the name to take only some." };
    glz::schema npcs{ .description = "NPCs in this instance, by script name. A name takes every NPC in npcs.yaml with that name. List ids under the name to take only some." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Document>
{
    glz::schema entrances{ .description = "NPCs that let players in, keyed by a name the instances use." };
    glz::schema instances{ .description = "Instances keyed by name, which is also the name of the script." };
};
