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
#include "data/enums/instance_entrance_type.h"
#include "data/enums/key_item.h"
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
    yaml::EnumToken<xi::ZoneId>                              zone;
    std::string                                              npc;
    std::optional<yaml::EnumToken<xi::InstanceEntranceType>> type;
    uint16                                                   event{};
    std::optional<uint32>                                    confirm;
    std::optional<uint16>                                    enter;
    std::optional<uint16>                                    member;
    std::optional<uint8>                                     area;
    std::optional<uint32>                                    ready_status;
    std::optional<uint8>                                     options;
    std::optional<std::vector<uint8>>                        levels;
    std::optional<std::string>                               closed;
};

struct Needs
{
    yaml::EnumToken<xi::KeyItem> key_item;
    std::optional<bool>          consume;
    std::optional<bool>          leader_only;
};

struct Outcome
{
    std::optional<uint16>             event;
    std::optional<std::vector<float>> at;
};

struct Exit
{
    std::optional<yaml::EnumToken<xi::ZoneId>> zone;
    std::optional<uint16>                      event;
    std::optional<bool>                        cutscene;
    std::optional<bool>                        manual_release;
    std::optional<std::vector<float>>          at;
    std::optional<Outcome>                     win;
    std::optional<Outcome>                     fail;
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

struct Doors
{
    std::optional<std::vector<std::string>> open;
    std::optional<std::vector<std::string>> shut;
};

struct Instance
{
    std::optional<std::string>                      entrance;
    std::optional<uint8>                            slot;
    std::optional<uint16>                           client_id;
    std::optional<std::vector<uint32>>              args;
    std::optional<Needs>                            needs;
    std::optional<bool>                             traded;
    std::optional<bool>                             alliance;
    std::optional<uint8>                            min_level;
    std::optional<uint8>                            min_players;
    std::optional<uint8>                            shared;
    std::optional<yaml::EnumToken<xi::ZoneOverlay>> overlay;
    uint8                                           time_limit{};
    std::vector<float>                              start;
    std::optional<Exit>                             exit;
    std::optional<Assault>                          assault;
    std::optional<Music>                            music;
    Entities                                        mobs;
    Entities                                        npcs;
    std::optional<Doors>                            doors;

    std::optional<std::map<std::string, std::vector<Entity>>> groups;
    std::optional<std::map<std::string, std::vector<float>>>  warps;

    std::optional<std::map<std::string, std::vector<std::vector<float>>>> places;
};

struct Document
{
    std::optional<Exit>                            exit;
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
    glz::schema type{ .description = "How the party gets in. Omitted means menu." };
    glz::schema event{ .description = "Event the leader gets from the NPC." };
    glz::schema confirm{ .description = "Option the client ends that event with once the party may go in. Omitted means 4." };
    glz::schema enter{ .description = "Event the leader gets when it is their turn. Only for a queue, where omitted means the fourth after event." };
    glz::schema member{ .description = "Event the other party members get. For a queue, omitted means the one after event." };
    glz::schema area{ .description = "Number both events know the destination by. Omitted when they take something else." };
    glz::schema ready_status{ .description = "Set when the client asks for the result through event updates instead of waiting for the registration packet (0x0BF): the status that lets the party in." };
    glz::schema options{ .description = "How many choices the menu has. Only for a queue.", .minimum = 1L, .maximum = 15L };
    glz::schema levels{ .description = "Up to two content levels the menu shows. Only for a queue." };
    glz::schema closed{ .description = "Message for a player who can enter nothing here, as in IDs.lua of the entrance's zone. Omitted means nothing_out_of_ordinary." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Needs>
{
    glz::schema key_item{ .description = "Key item to go in with." };
    glz::schema consume{ .description = "Whether it is gone once they are in. Omitted means it is." };
    glz::schema leader_only{ .description = "Whether only the leader needs it. Omitted means everyone does." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Outcome>
{
    glz::schema event{ .description = "Event that plays before players leave. Omitted sends them out at once." };
    glz::schema at{ .description = "Where they land, when it differs too." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Exit>
{
    glz::schema zone{ .description = "Zone players leave to. Omitted means the entrance's." };
    glz::schema event{ .description = "Event that plays before players leave. Omitted sends them out at once." };
    glz::schema cutscene{ .description = "Lock players in place during the event." };
    glz::schema manual_release{ .description = "After a win, players stay until a script releases them." };
    glz::schema at{ .description = "Where they land, as x, y, z and optionally a facing of 0-255. Omitted leaves it to the zone's script." };
    glz::schema win{ .description = "Replaces the event after a win." };
    glz::schema fail{ .description = "Replaces the event after a loss: the time is up, everyone fell, or a script ended it." };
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
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Doors>
{
    glz::schema open{ .description = "Open when the run begins." };
    glz::schema shut{ .description = "Shut when the run begins." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Instance>
{
    glz::schema entrance{ .description = "Key of the entrance players use. Omitted means a script starts it." };
    glz::schema slot{ .description = "Option in the entrance's menu.", .minimum = 1L, .maximum = 15L };
    glz::schema client_id{ .description = "Number the client sends back for this instance, for an entrance that tells them apart by one." };
    glz::schema args{ .description = "Event parameters, for an entrance without slots. When several instances have them, the event gets all their bits." };
    glz::schema needs{ .description = "Key item to go in with. Anything else is up to canJoin in a script." };
    glz::schema traded{ .description = "Whether only a trade opens it. Omitted means it is in the entrance's menu." };
    glz::schema alliance{ .description = "Whether the whole alliance goes in through the entrance. Omitted means only the party." };
    glz::schema min_level{ .description = "Level everyone needs. Omitted means any." };
    glz::schema min_players{ .description = "How many players have to go in together. Omitted means one is enough.", .minimum = 2L };
    glz::schema shared{ .description = "How many players one run holds. Whoever enters joins a run that has room and the same settings, instead of starting their own. Omitted means a run is for one party or alliance." };
    glz::schema overlay{ .description = "Entity list that replaces the zone's own, from the zone's overlays directory. Omitted means none." };
    glz::schema time_limit{ .description = "Minutes until the instance ends.", .minimum = 1L, .maximum = 255L };
    glz::schema start{ .description = "Where players arrive, as x, y, z and optionally a facing of 0-255." };
    glz::schema exit{ .description = "How a run ends and where players go, also when they log in and their run is gone. Replaces what the exit of the file says." };
    glz::schema assault{ .description = "Assault orders, points and rewards." };
    glz::schema music{ .description = "Music that replaces the zone's. Omitted slots keep the zone's music." };
    glz::schema mobs{ .description = "Mobs in this instance, by script name. A name takes every placed spawn in mobs.yaml with that name. List ids under the name to take only some." };
    glz::schema npcs{ .description = "NPCs in this instance, by script name. A name takes every NPC in npcs.yaml with that name. List ids under the name to take only some." };
    glz::schema doors{ .description = "Doors in this instance, by script name, as in npcs.yaml. A step can open more." };
    glz::schema groups{ .description = "More mobs, by the name of a group. They stay down until the script brings the group up, with a step or by itself." };
    glz::schema warps{ .description = "Places a script can move players to, by name, as x, y, z and optionally a facing of 0-255." };
    glz::schema places{ .description = "Lists of places by name, for a script that puts something at a random one, or walks someone along them." };
};

template <>
struct glz::json_schema<xi::data::datasets::zones::instances::wire::Document>
{
    glz::schema exit{ .description = "The exit of every instance here, except for what an instance has in its own." };
    glz::schema entrances{ .description = "NPCs that let players in, keyed by a name the instances use." };
    glz::schema instances{ .description = "Instances keyed by name, which is also the name of the script." };
};
