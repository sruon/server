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

#include <algorithm>
#include <array>

#include "instance.h"

#include "ai/ai_container.h"
#include "entities/char_entity.h"
#include "event_info.h"
#include "lua/luautils.h"
#include "utils/instanceutils.h"
#include "utils/zoneutils.h"
#include "zone.h"

#include "common/timer.h"

namespace
{

constexpr auto kWipeTimeout = 180s;

// How much time is left when players are told.
constexpr std::array kTimeWarnings{ 600s, 300s, 60s, 30s, 10s };

auto nextRunId() -> uint32
{
    static uint32 lastRunId = 0;

    return ++lastRunId;
}

} // namespace

CInstance::CInstance(Scheduler& scheduler, MapConfig config, CZone* zone, const InstanceRecord& record, std::map<std::string, uint32> settings)
: CZoneEntities(scheduler, config, zone, nextRunId())
, record_(record)
, settings_(std::move(settings))
, m_timeLimit(std::chrono::minutes(record.Data.TimeLimit))
, m_startTime(timer::now())
, m_lastTimeCheck(m_startTime)
, lastStanding_(m_startTime)
, m_entryloc(record.Data.Start)
{
    TracyZoneScoped;
}

CInstance::~CInstance()
{
    TracyZoneScoped;
}

auto CInstance::data() const -> const xi::data::InstanceData&
{
    return record_.Data;
}

auto CInstance::scriptPath() const -> const std::string&
{
    return record_.ScriptPath;
}

auto CInstance::assault() const -> const Maybe<xi::data::InstanceAssaultData>&
{
    return record_.Data.Assault;
}

auto CInstance::settings() const -> const std::map<std::string, uint32>&
{
    return settings_;
}

auto CInstance::isOpenTo(const InstanceRecord& record, const std::map<std::string, uint32>& settings, const uint8 players) const -> bool
{
    return &record == &record_ && m_status == INSTANCE_NORMAL && m_registeredChars.size() + players <= record.Data.Shared && settings == settings_;
}

auto CInstance::warp(const std::string& name) const -> Maybe<position_t>
{
    if (const auto found = record_.Data.Warps.find(name); found != record_.Data.Warps.end())
    {
        return found->second;
    }

    return std::nullopt;
}

auto CInstance::places(const std::string& name) const -> Maybe<std::vector<position_t>>
{
    if (const auto found = record_.Data.Places.find(name); found != record_.Data.Places.end())
    {
        return found->second;
    }

    return std::nullopt;
}

auto CInstance::GetProgress() const -> uint32
{
    return m_progress;
}

auto CInstance::GetStage() const -> uint32
{
    return m_stage;
}

/************************************************************************
 *                                                                       *
 *  Registers a char to the char list (and sets first one as leader)     *
 *                                                                       *
 ************************************************************************/

void CInstance::RegisterChar(CCharEntity* PChar)
{
    if (m_registeredChars.empty())
    {
        m_commander = PChar->id;
    }

    if (!CharRegistered(PChar))
    {
        m_registeredChars.emplace_back(PChar->id);
    }
}

// Someone who never came in would be left with a pointer to a run that is gone.
void CInstance::unregisterChars()
{
    for (const auto charId : m_registeredChars)
    {
        if (auto* PChar = zoneutils::GetChar(charId); PChar && PChar->PInstance == this)
        {
            PChar->PInstance = nullptr;
        }
    }

    m_registeredChars.clear();
}

auto CInstance::GetLevelCap() const -> uint8
{
    return m_levelcap;
}

// Mob levels are written for level 75 players. A cap lowers both by the same amount.
auto CInstance::cappedMobLevel(const uint8 level) const -> uint8
{
    constexpr uint8 uncappedLevel = 75;

    if (m_levelcap == 0 || m_levelcap >= uncappedLevel)
    {
        return level;
    }

    return static_cast<uint8>(std::max(level - (uncappedLevel - m_levelcap), 1));
}

auto CInstance::GetName() const -> const std::string&
{
    return record_.Data.Name;
}

auto CInstance::GetEntryLoc() -> position_t
{
    return m_entryloc;
}

void CInstance::setEntryLoc(const position_t& at)
{
    m_entryloc = at;
}

auto CInstance::GetTimeLimit() -> timer::duration
{
    return m_timeLimit;
}

void CInstance::SetTimeLimit(timer::duration time)
{
    m_timeLimit = time;
}

void CInstance::setTimeLeft(timer::duration time)
{
    m_timeLimit = GetElapsedTime(timer::now()) + time;
}

auto CInstance::timeLeft() -> timer::duration
{
    return std::max(m_timeLimit - GetElapsedTime(timer::now()), timer::duration::zero());
}

auto CInstance::GetElapsedTime(timer::time_point tick) -> timer::duration
{
    // no reason to allow returning a negative elapsed time, can happen if map server is delayed and processing a previous tick
    return std::max(timer::duration(0s), tick - m_startTime);
}

auto CInstance::GetLocalVar(const std::string& name) const -> uint64_t
{
    auto var = localVars_.find(name);
    return var != localVars_.end() ? var->second : 0;
}

void CInstance::SetLevelCap(uint8 cap)
{
    m_levelcap = cap;
}

void CInstance::SetProgress(uint32 progress)
{
    m_progress = progress;
    luautils::OnInstanceProgress(this);
}

void CInstance::SetStage(uint32 stage)
{
    m_stage = stage;
}

void CInstance::SetLocalVar(const std::string& name, uint64_t value)
{
    localVars_[name] = value;
}

void CInstance::CheckTime(timer::time_point tick)
{
    if (released_ || tick < m_lastTimeCheck + 1s)
    {
        return;
    }

    m_lastTimeCheck = tick;

    bool standing = false;
    ForEachChar(
        [&](CCharEntity* PChar)
        {
            standing = standing || PChar->isAlive();
        });

    if (standing)
    {
        lastStanding_  = tick;
        wipeAnnounced_ = false;
    }

    const auto elapsed  = GetElapsedTime(tick);
    const auto timeLeft = m_timeLimit - elapsed;
    const auto seconds  = static_cast<uint32>(timer::count_seconds(elapsed));
    if (timeLeft <= 0s || tick - lastStanding_ >= kWipeTimeout)
    {
        // A run that is already won ends as one.
        Fail();
        release();
        return;
    }

    if (m_status != INSTANCE_NORMAL || m_enteredChars.empty())
    {
        secondsTicked_ = seconds;
        return;
    }

    if (!standing && !wipeAnnounced_ && !CharListEmpty())
    {
        wipeAnnounced_ = true;
        luautils::OnInstanceWipe(this);
    }

    // Time can jump past several of these, only the last one still holds.
    const auto due = static_cast<size_t>(
        std::ranges::count_if(
            kTimeWarnings,
            [&](const auto warning)
            {
                return timeLeft <= warning;
            }));
    if (due > warningsGiven_)
    {
        warningsGiven_ = due;
        luautils::OnInstanceTimeWarning(this, static_cast<uint32>(kTimeWarnings[due - 1].count()));
    }

    checkGroups();

    // Zone ticks don't fall on whole seconds, and scripts must not miss one.
    while (m_status == INSTANCE_NORMAL && secondsTicked_ < seconds)
    {
        luautils::OnInstanceTick(this, ++secondsTicked_);
    }
}

auto CInstance::inGroup(const uint32 mobId) const -> bool
{
    return std::ranges::any_of(
        record_.Groups,
        [&](const auto& group)
        {
            return std::ranges::contains(group.second, mobId);
        });
}

auto CInstance::groupMobs(const std::string& name) -> std::vector<CMobEntity*>
{
    const auto group = record_.Groups.find(name);
    if (group == record_.Groups.end())
    {
        ShowErrorFmt("CInstance::groupMobs: instance '{}' has no group '{}'", GetName(), name);
        return {};
    }

    std::vector<CMobEntity*> mobs;
    for (const auto mobId : group->second)
    {
        if (auto* PMob = dynamic_cast<CMobEntity*>(GetEntity(mobId & 0xFFF, TYPE_MOB)))
        {
            mobs.emplace_back(PMob);
        }
    }

    return mobs;
}

auto CInstance::spawnGroup(const std::string& name, const Maybe<uint8> count) -> std::vector<uint32>
{
    TracyZoneScoped;

    auto mobs = groupMobs(name);
    if (count)
    {
        std::erase_if(
            mobs,
            [](const CMobEntity* PMob)
            {
                return PMob->PAI->IsSpawned();
            });

        xirand::ShuffleInPlace(mobs);
        mobs.resize(std::min<size_t>(*count, mobs.size()));
    }

    std::vector<uint32> mobIds;
    for (auto* PMob : mobs)
    {
        PMob->m_AllowRespawn = PMob->m_RespawnTime > 0s;

        if (!PMob->PAI->IsSpawned())
        {
            PMob->Spawn();
        }

        groupsUp_.insert(name);
        mobIds.emplace_back(PMob->id);
    }

    return mobIds;
}

void CInstance::despawnGroups()
{
    TracyZoneScoped;

    for (const auto& name : std::exchange(groupsUp_, {}))
    {
        for (auto* PMob : groupMobs(name))
        {
            PMob->m_AllowRespawn = false;

            if (PMob->PAI->IsSpawned())
            {
                PMob->PAI->Despawn();
            }
        }
    }
}

void CInstance::checkGroups()
{
    // A script can spawn other groups when it hears about one.
    for (const auto& name : std::set<std::string>{ groupsUp_ })
    {
        const auto isAlive = [](const CMobEntity* PMob)
        {
            return PMob->isAlive();
        };

        if (std::ranges::none_of(groupMobs(name), isAlive))
        {
            groupsUp_.erase(name);
            luautils::OnInstanceGroupDefeated(this, name);
        }
    }
}

auto CInstance::CharRegistered(CCharEntity* PChar) -> bool
{
    return std::ranges::contains(m_registeredChars, PChar->id);
}

void CInstance::ClearEntities()
{
    auto clearStates = [](CBattleEntity* entity)
    {
        if (static_cast<CBattleEntity*>(entity)->isAlive())
        {
            entity->PAI->ClearStateStack();
        }
    };

    ForEachChar(
        [&](CCharEntity* PChar)
        {
            clearStates(PChar);
        });

    ForEachMob(
        [&](CMobEntity* PMob)
        {
            clearStates(PMob);
        });

    ForEachPet(
        [&](CPetEntity* PPet)
        {
            clearStates(PPet);
        });

    ForEachTrust(
        [&](CTrustEntity* PTrust)
        {
            clearStates(PTrust);
        });
}

void CInstance::Fail()
{
    if (m_status != INSTANCE_NORMAL)
    {
        return;
    }

    m_status = INSTANCE_FAILED;

    ClearEntities();

    luautils::OnInstanceFail(this);

    release();
}

auto CInstance::Failed() -> bool
{
    return m_status == INSTANCE_FAILED;
}

void CInstance::Complete()
{
    if (m_status != INSTANCE_NORMAL)
    {
        return;
    }

    m_status = INSTANCE_COMPLETE;

    ClearEntities();

    luautils::OnInstanceComplete(this);

    if (!record_.Data.Win.ManualRelease)
    {
        release();
    }
}

auto CInstance::Completed() -> bool
{
    return m_status == INSTANCE_COMPLETE;
}

void CInstance::release()
{
    if (released_ || m_status == INSTANCE_NORMAL)
    {
        return;
    }

    released_ = true;

    const auto& ending = outcome();
    ForEachChar(
        [&](CCharEntity* PChar)
        {
            if (!ending.Event)
            {
                sendOut(PChar);
                return;
            }

            // Freed when the next event starts.
            auto* PEvent    = new EventInfo();
            PEvent->eventId = *ending.Event;
            if (ending.Cutscene)
            {
                PEvent->type = CUTSCENE;
            }

            PChar->queueEvent(PEvent);
        });
}

auto CInstance::released() const -> bool
{
    return released_;
}

// The exit event takes its player out. A script can start it for one player while the others stay.
// Except for assaults, where the leader's event takes everyone in, each player goes in when theirs ends.
void CInstance::onEventEnd(CCharEntity* PChar, const int32 eventId)
{
    if (PChar->loc.zone == GetZone())
    {
        // Someone can leave a run that goes on with the event of a win.
        if (record_.Data.Win.Event == eventId || record_.Data.Fail.Event == eventId)
        {
            sendOut(PChar);
        }

        return;
    }

    const auto& entrance = record_.Entrance;
    if (!entrance || entrance->Type == xi::InstanceEntranceType::Menu || entrance->Zone != PChar->getZone())
    {
        return;
    }

    const auto leaderEvent = [&]
    {
        if (entrance->Type == xi::InstanceEntranceType::Queue)
        {
            return entrance->EnterEvent;
        }

        return entrance->Event;
    }();

    if (eventId == leaderEvent || eventId == entrance->MemberEvent)
    {
        sendTo(PChar, GetZone()->GetID(), {});
    }
}

auto CInstance::outcome() const -> const xi::data::InstanceOutcomeData&
{
    if (m_status == INSTANCE_COMPLETE)
    {
        return record_.Data.Win;
    }

    return record_.Data.Fail;
}

void CInstance::sendOut(CCharEntity* PChar)
{
    if (PChar->status != xi::Status::Disappear)
    {
        luautils::OnInstanceLeave(PChar, this);
        sendTo(PChar, record_.Data.Exit.Zone, outcome().At.value_or(record_.Data.Exit.At));
    }
}

void CInstance::sendTo(CCharEntity* PChar, const xi::ZoneId zoneId, const position_t& at) const
{
    // Already on their way.
    if (PChar->status == xi::Status::Disappear)
    {
        return;
    }

    PChar->loc.p               = at;
    PChar->loc.destination     = zoneId;
    PChar->loc.boundary        = 0;
    PChar->m_moghouseID        = 0;
    PChar->status              = xi::Status::Disappear;
    PChar->requestedZoneChange = true;
}

auto CInstance::CheckFirstEntry(uint32 id) -> bool
{
    // insert returns a pair (iterator,inserted)
    return m_enteredChars.insert(id).second;
}

auto CInstance::GetSoloBattleMusic() -> uint16
{
    return record_.Data.Music.BattleSolo.value_or(GetZone()->GetSoloBattleMusic());
}

auto CInstance::GetPartyBattleMusic() -> uint16
{
    return record_.Data.Music.BattleParty.value_or(GetZone()->GetPartyBattleMusic());
}

auto CInstance::GetBackgroundMusicDay() -> uint16
{
    return record_.Data.Music.Day.value_or(GetZone()->GetBackgroundMusicDay());
}

auto CInstance::GetBackgroundMusicNight() -> uint16
{
    return record_.Data.Music.Night.value_or(GetZone()->GetBackgroundMusicNight());
}

// Certain instances with multiple sub-maps use alternative entity lists replacing the base list
// The client needs it to know which DATs to load.
auto CInstance::overlay() const -> xi::ZoneOverlay
{
    return record_.Data.Overlay;
}
