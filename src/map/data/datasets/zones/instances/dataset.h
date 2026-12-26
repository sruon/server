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
#include "common/types/maybe.h"
#include "common/types/position.h"
#include "data/datasets/zones/mobs/dataset.h"
#include "data/datasets/zones/npcs/dataset.h"
#include "data/enums/assault_mission.h"
#include "data/enums/instance_entrance_type.h"
#include "data/enums/key_item.h"
#include "data/enums/zone.h"
#include "data/enums/zone_overlay.h"

#include <map>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace xi::data
{

struct InstanceEntityData
{
    std::string         Name;
    std::vector<uint32> Ids; // empty takes every placed entity with this name
};

struct InstanceMusicData
{
    Maybe<uint16> Day;
    Maybe<uint16> Night;
    Maybe<uint16> BattleSolo;
    Maybe<uint16> BattleParty;
};

// An NPC in another zone that lets players in.
struct InstanceEntranceData
{
    std::string              Name;
    xi::ZoneId               Zone{};
    std::string              Npc;
    xi::InstanceEntranceType Type{};
    uint16                   Event{};
    uint32                   Confirm{};
    uint16                   EnterEvent{}; // the leader's, once it is their turn
    uint16                   MemberEvent{};
    uint8                    Area{};
    Maybe<uint32>            ReadyStatus;
    uint8                    Options{}; // choices in the menu
    std::vector<uint8>       Levels;    // shown in the menu
    std::string              Closed;    // message for those who can enter nothing

    auto operator==(const InstanceEntranceData&) const -> bool = default;
};

struct InstanceRequirementData
{
    xi::KeyItem KeyItem{};
    bool        Consume{};
    bool        LeaderOnly{};
};

struct InstanceOutcomeData
{
    Maybe<uint16>     Event; // none sends players out at once
    bool              Cutscene{};
    bool              ManualRelease{};
    Maybe<position_t> At;
};

struct InstanceExitData
{
    xi::ZoneId Zone{};
    position_t At{}; // all zeroes leaves the spot to the exit zone's onZoneIn
};

struct InstanceAssaultData
{
    xi::AssaultMission        Mission{};
    uint8                     SuggestedLevel{};
    uint16                    Points{};
    std::pair<uint8, uint8>   ReleaseGrid; // map grid of the Rune of Release, A and 1 are both the first
    Maybe<position_t>         RuneOfRelease;
    Maybe<position_t>         AncientLockbox;
    std::vector<LootRollData> Appraisal;
    std::vector<LootRollData> Bonus;
};

struct InstanceData
{
    std::string                     Name;
    std::string                     Entrance;   // empty when only a script starts it
    uint8                           Slot{};     // the entrance's menu option, 0 when it has no menu
    uint16                          ClientId{}; // what the client knows it by, 0 when it does not
    std::vector<uint32>             Args;       // entrance event parameters, when it has no menu
    Maybe<InstanceRequirementData>  Requires;
    bool                            Traded{};   // only a trade opens it, the menu does not have it
    bool                            Alliance{}; // the whole alliance goes in, not just the party
    uint8                           MinLevel{};
    uint8                           MinPlayers{}; // players who have to go in together
    uint8                           Shared{};     // players one run holds when others can join it, 0 when they can not
    xi::ZoneOverlay                 Overlay{};    // None uses the zone's own entities
    uint8                           TimeLimit{};  // minutes
    position_t                      Start{};
    InstanceOutcomeData             Win{};
    InstanceOutcomeData             Fail{};
    InstanceExitData                Exit{};
    Maybe<InstanceAssaultData>      Assault;
    InstanceMusicData               Music{};
    std::vector<InstanceEntityData> Mobs;
    std::vector<InstanceEntityData> Npcs;
    std::map<std::string, bool>     Doors; // whether each is open when the run begins

    std::map<std::string, std::vector<InstanceEntityData>> Groups; // mobs that stay down until the script brings up their group
    std::map<std::string, position_t>                      Warps;
    std::map<std::string, std::vector<position_t>>         Places;
};

struct Instances
{
    std::vector<InstanceEntranceData> Entrances;
    std::vector<InstanceData>         Records;
};

// The entities an instance lists. These throw when a name or an id matches nothing.
auto pickMobs(const InstanceData& instance, const Mobs& mobs) -> std::vector<MobSpawnData>; // those of its groups too
auto pickGroups(const InstanceData& instance, const Mobs& mobs) -> std::map<std::string, std::vector<uint32>>;
auto pickNpcs(const InstanceData& instance, const Npcs& npcs) -> Npcs;

} // namespace xi::data

namespace xi::data::datasets::zones::instances::wire
{

struct Document;

}

namespace xi::data::datasets::zones::instances
{

struct Dataset
{
    using Records      = xi::data::Instances;
    using YamlDocument = wire::Document;

    static constexpr std::string_view kDataPath{ "instances" };
    static constexpr std::string_view kTitle{ "Zone Instances" };
    static constexpr std::string_view kDescription{ "Instances of one zone: where players enter, how a run ends, and which mobs and NPCs it contains." };

    static auto decode(std::string_view text) -> Records;

    static void verifyZone(const Records& records, xi::ZoneId zoneId);
};

} // namespace xi::data::datasets::zones::instances
