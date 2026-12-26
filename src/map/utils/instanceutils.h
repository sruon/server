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

#pragma once

#include "common/scheduler/scheduler.h"
#include "data/datasets/zones/instances/dataset.h"
#include "data/enums/zone.h"
#include "map_config.h"

#include <map>
#include <optional>
#include <string>
#include <vector>

class CCharEntity;

// An instance from a zone's instances.yaml, with the mobs and NPCs it lists.
struct InstanceRecord
{
    xi::data::InstanceData                     Data;
    std::string                                ScriptPath;
    Maybe<xi::data::InstanceEntranceData>      Entrance;
    std::vector<xi::data::MobSpawnData>        Mobs; // those of the groups too
    xi::data::Npcs                             Npcs;
    std::map<std::string, std::vector<uint32>> Groups;
};

namespace instanceutils
{

// An NPC that lets players into the instances of another zone.
struct InstanceEntrance
{
    xi::ZoneId                                 Destination;
    const xi::data::InstanceEntranceData&      Data;
    const std::vector<xi::data::InstanceData>& Instances; // of the whole zone, not all of them use this entrance
};

struct InstanceRequest
{
    uint32                        CharId{};
    xi::ZoneId                    ZoneId{};
    std::string                   Name;
    std::map<std::string, uint32> Settings;
    uint8                         Players{ 1 }; // how many go in
};

// Reads every instances.yaml, including those of zones this process does not run. Exits when one is not valid.
void LoadCatalog();

// The entrances and instances of a zone, or nullptr when it has none.
auto GetCatalog(xi::ZoneId zoneId) -> const xi::data::Instances*;

// The entrance an NPC is, once for every zone it leads to. Empty when it is none.
auto GetEntrances(xi::ZoneId zoneId, const std::string& npc) -> std::vector<InstanceEntrance>;

// Where someone without a run leaves to: the exit into the zone they came from, or else the first exit there is.
auto GetExit(xi::ZoneId zoneId, xi::ZoneId previousZone) -> xi::data::InstanceExitData;

void LoadZone(xi::ZoneId zoneId, const xi::data::Mobs& mobs, const xi::data::Npcs& npcs);

// Loads the script on first use and returns the path it is cached under. Works before the zone itself is loaded.
auto GetScriptPath(xi::ZoneId zoneId, const std::string& name) -> std::string;

void RequestInstance(xi::ZoneId zoneId, const std::string& name, std::map<std::string, uint32> settings, uint8 players, CCharEntity* PRequester);
auto CheckInstance(Scheduler& scheduler, MapConfig config) -> Task<void>; // Called at the end of every tick by time_server

}; // namespace instanceutils
