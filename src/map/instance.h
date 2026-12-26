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

#include "data/datasets/zones/instances/dataset.h"
#include "data/enums/zone_overlay.h"
#include "zone_entities.h"
#include <common/macros.h>

#include <common/types/hash_map.h>

#include <map>
#include <set>

enum INSTANCE_STATUS
{
    INSTANCE_NORMAL,
    INSTANCE_FAILED,
    INSTANCE_COMPLETE
};

struct InstanceRecord;

class CInstance : public CZoneEntities
{
public:
    CInstance(Scheduler& scheduler, MapConfig config, CZone* zone, const InstanceRecord& record, std::map<std::string, uint32> settings);
    ~CInstance();

    DISALLOW_COPY_AND_MOVE(CInstance);

    void RegisterChar(CCharEntity*);
    void unregisterChars();

    auto data() const -> const xi::data::InstanceData&;
    auto scriptPath() const -> const std::string&;
    auto assault() const -> const Maybe<xi::data::InstanceAssaultData>&;
    auto settings() const -> const std::map<std::string, uint32>&; // what was picked at the entrance

    // Whether this many players can join this run instead of starting one.
    auto isOpenTo(const InstanceRecord& record, const std::map<std::string, uint32>& settings, uint8 players) const -> bool;

    auto places(const std::string& name) const -> Maybe<std::vector<position_t>>;
    auto warp(const std::string& name) const -> Maybe<position_t>;

    auto GetLevelCap() const -> uint8;
    auto cappedMobLevel(uint8 level) const -> uint8;
    auto GetName() const -> const std::string&;
    auto GetEntryLoc() -> position_t;                               // Get entry location
    auto GetTimeLimit() -> timer::duration;                         // Get instance time limit
    auto GetProgress() const -> uint32;                             // Tracks the progress through the current stage
    auto GetStage() const -> uint32;                                // Tracks the progress through the instance (eg. floor #)
    auto GetElapsedTime(timer::time_point tick) -> timer::duration; // Get elapsed time so far
    auto timeLeft() -> timer::duration;
    auto GetLocalVar(const std::string& name) const -> uint64_t;

    void SetLevelCap(uint8 cap);
    void SetTimeLimit(timer::duration time); // Set instance time limit
    void setTimeLeft(timer::duration time);  // Ends the run this long from now
    void setEntryLoc(const position_t& at);  // Moves where players arrive from here on
    void SetProgress(uint32 progress);       // Set progress through current stage
    void SetStage(uint32 stage);             // Set current stage (eg. floor #)
    void SetLocalVar(const std::string& name, uint64_t value);

    void CheckTime(timer::time_point tick);          // Runs once a second: time limit, warnings, wipes and the script's own tick
    auto CharRegistered(CCharEntity* PChar) -> bool; // Check if PChar is registered to this instance
    void ClearEntities();
    void Fail();                             // Loses the run and lets players out
    auto Failed() -> bool;                   // Checks if instance is failed
    void Complete();                         // Wins the run, and lets players out unless a script does that later
    auto Completed() -> bool;                // Checks if instance is completed
    auto CheckFirstEntry(uint32 id) -> bool; // Checks if this is the first time a char is entering

    // Mobs that share a name in instances.yaml. Scripts hear when the last mob of a spawned group is down.
    auto inGroup(uint32 mobId) const -> bool;
    auto spawnGroup(const std::string& name, Maybe<uint8> count = std::nullopt) -> std::vector<uint32>; // the ids of those it spawned, a random few when there is a count
    void despawnGroups();

    // Plays the exit event of a decided run. Players leave when it ends.
    void release();
    auto released() const -> bool;
    void onEventEnd(CCharEntity* PChar, int32 eventId);

    auto GetSoloBattleMusic() -> uint16;
    auto GetPartyBattleMusic() -> uint16;
    auto GetBackgroundMusicDay() -> uint16;
    auto GetBackgroundMusicNight() -> uint16;

    auto overlay() const -> xi::ZoneOverlay;

private:
    auto outcome() const -> const xi::data::InstanceOutcomeData&;
    void sendOut(CCharEntity* PChar);
    void sendTo(CCharEntity* PChar, xi::ZoneId zoneId, const position_t& at) const;
    auto groupMobs(const std::string& name) -> std::vector<CMobEntity*>;
    void checkGroups();

    const InstanceRecord&         record_; // owned by instanceutils, which keeps it for the life of the process
    std::map<std::string, uint32> settings_;
    std::set<std::string>         groupsUp_;
    uint32                        m_commander{ 0 };
    uint8                         m_levelcap{ 0 };
    timer::duration               m_timeLimit{ timer::duration::zero() };
    timer::time_point             m_startTime;
    timer::time_point             m_lastTimeCheck;
    timer::time_point             lastStanding_; // when someone was last in here and alive
    bool                          wipeAnnounced_{ false };
    size_t                        warningsGiven_{ 0 };
    uint32                        secondsTicked_{ 0 };
    bool                          released_{ false };
    uint32                        m_progress{ 0 };
    uint32                        m_stage{ 0 };
    position_t                    m_entryloc{};
    INSTANCE_STATUS               m_status{ INSTANCE_NORMAL };
    std::vector<uint32>           m_registeredChars;
    std::set<uint32>              m_enteredChars;

    HashMap<std::string, uint64_t> localVars_;
};
