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

#include "lua_instance.h"

#include "common/logging.h"
#include "common/timer.h"

#include "entities/npc_entity.h"
#include "instance.h"
#include "lua_base_entity.h"
#include "lua_zone.h"
#include "luautils.h"
#include "utils/mobutils.h"

namespace
{

template <typename Value>
auto toTable(const std::vector<Value>& values) -> sol::table
{
    auto table = lua.create_table();
    for (const auto& value : values)
    {
        table.add(value);
    }

    return table;
}

// What setPos takes.
auto positionToTable(const position_t& at) -> sol::table
{
    return lua.create_table_with("x", at.x, "y", at.y, "z", at.z, "rotation", at.rotation);
}

} // namespace

CLuaInstance::CLuaInstance(CInstance* PInstance)
: m_PLuaInstance(PInstance)
{
    if (PInstance == nullptr)
    {
        ShowError("CLuaInstance created with nullptr instead of valid CInstance*!");
    }
}

auto CLuaInstance::getName() -> const std::string&
{
    return m_PLuaInstance->GetName();
}

auto CLuaInstance::getZone() -> CLuaZone
{
    return CLuaZone(m_PLuaInstance->GetZone());
}

auto CLuaInstance::getChars() -> sol::table
{
    // clang-format off
    auto table = lua.create_table();
    m_PLuaInstance->ForEachChar([&](CCharEntity* PChar)
    {
        table.add(CLuaBaseEntity(PChar));
    });
    return table;
    // clang-format on
}

auto CLuaInstance::getMobs() -> sol::table
{
    // clang-format off
    auto table = lua.create_table();
    m_PLuaInstance->ForEachMob([&](CMobEntity* PMob)
    {
        table.add(CLuaBaseEntity(PMob));
    });
    return table;
    // clang-format on
}

auto CLuaInstance::getNpcs() -> sol::table
{
    // clang-format off
    auto table = lua.create_table();
    m_PLuaInstance->ForEachNpc([&](CNpcEntity* PNpc)
    {
        table.add(CLuaBaseEntity(PNpc));
    });
    return table;
    // clang-format on
}

auto CLuaInstance::getTimeLimit() -> uint32
{
    return static_cast<uint32>(timer::count_seconds(m_PLuaInstance->GetTimeLimit()));
}

auto CLuaInstance::getEntryPos() -> sol::table
{
    position_t entry = m_PLuaInstance->GetEntryLoc();
    sol::table table = lua.create_table();

    table["x"]   = entry.x;
    table["y"]   = entry.y;
    table["z"]   = entry.z;
    table["rot"] = entry.rotation;

    return table;
}

auto CLuaInstance::getLevelCap() -> uint8
{
    return m_PLuaInstance->GetLevelCap();
}

/************************************************************************
 *  Function: getAssault()
 *  Purpose : Returns the assault settings from instances.yaml, or nil
 *  Example : local grid = instance:getAssault().releaseGrid
 ************************************************************************/

auto CLuaInstance::getAssault() -> sol::object
{
    return luautils::AssaultToTable(m_PLuaInstance->assault());
}

auto CLuaInstance::getProgress() -> uint32
{
    return m_PLuaInstance->GetProgress();
}

auto CLuaInstance::getEntity(uint16 targid, const sol::object& filterObj) -> CBaseEntity*
{
    uint8 filter = -1;
    if (filterObj.is<uint8>())
    {
        filter = filterObj.as<uint8>();
    }

    return m_PLuaInstance->GetEntity(targid, filter);
}

auto CLuaInstance::getStage() -> uint32
{
    return m_PLuaInstance->GetStage();
}

auto CLuaInstance::getLocalVar(const std::string& name) -> uint64_t
{
    return m_PLuaInstance->GetLocalVar(name);
}

void CLuaInstance::setLevelCap(uint8 cap)
{
    m_PLuaInstance->SetLevelCap(cap);
}

void CLuaInstance::setTimeLimit(uint32 seconds)
{
    m_PLuaInstance->SetTimeLimit(std::chrono::seconds(seconds));
}

void CLuaInstance::setTimeLeft(uint32 seconds)
{
    m_PLuaInstance->setTimeLeft(std::chrono::seconds(seconds));
}

auto CLuaInstance::getTimeLeft() -> uint32
{
    return static_cast<uint32>(timer::count_seconds(m_PLuaInstance->timeLeft()));
}

/************************************************************************
 *  Function: getSettings()
 *  Purpose : Returns what was picked at the entrance
 *  Example : local difficulty = instance:getSettings().difficulty
 ************************************************************************/

auto CLuaInstance::getSettings() -> sol::table
{
    auto table = lua.create_table();
    for (const auto& [name, value] : m_PLuaInstance->settings())
    {
        table[name] = value;
    }

    return table;
}

/************************************************************************
 *  Function: getWarp()
 *  Purpose : Returns a warp from instances.yaml, or nil
 *  Example : player:setPos(instance:getWarp('second_floor'))
 ************************************************************************/

auto CLuaInstance::getWarp(const std::string& name) -> sol::table
{
    const auto at = m_PLuaInstance->warp(name);
    if (!at)
    {
        ShowErrorFmt("CLuaInstance::getWarp: instance '{}' has no warp '{}'", m_PLuaInstance->GetName(), name);
        return sol::lua_nil;
    }

    return positionToTable(*at);
}

/************************************************************************
 *  Function: getPlaces()
 *  Purpose : Returns a list of places from instances.yaml, or nil
 *  Example : npc:setPos(utils.randomEntry(instance:getPlaces('mines')))
 ************************************************************************/

auto CLuaInstance::getPlaces(const std::string& name) -> sol::table
{
    const auto places = m_PLuaInstance->places(name);
    if (!places)
    {
        ShowErrorFmt("CLuaInstance::getPlaces: instance '{}' has no places '{}'", m_PLuaInstance->GetName(), name);
        return sol::lua_nil;
    }

    auto table = lua.create_table();
    for (const auto& at : *places)
    {
        table.add(positionToTable(at));
    }

    return table;
}

/************************************************************************
 *  Function: setEntryPos()
 *  Purpose : Changes where players arrive, when that depends on what was picked
 *  Example : instance:setEntryPos(instance:getWarp('expedition_2'))
 ************************************************************************/

void CLuaInstance::setEntryPos(const sol::table& at)
{
    position_t entry{};
    entry.x        = at.get_or("x", 0.0f);
    entry.y        = at.get_or("y", 0.0f);
    entry.z        = at.get_or("z", 0.0f);
    entry.rotation = at.get_or<uint8>("rotation", 0);

    m_PLuaInstance->setEntryLoc(entry);
}

/************************************************************************
 *  Function: spawnGroup()
 *  Purpose : Spawns the mobs of a group from instances.yaml
 *  Example : instance:spawnGroup('second_floor')
 *  Notes   : Returns their ids. onGroupDefeated runs once all of them are down
 *          : With a number after the name, only that many of them come up, at random
 ************************************************************************/

auto CLuaInstance::spawnGroup(const std::string& name, const sol::optional<uint8> count) -> sol::table
{
    if (count)
    {
        return toTable(m_PLuaInstance->spawnGroup(name, *count));
    }

    return toTable(m_PLuaInstance->spawnGroup(name));
}

void CLuaInstance::despawnGroups()
{
    m_PLuaInstance->despawnGroups();
}

/************************************************************************
 *  Function: getData()
 *  Purpose : Returns a table of the run's own, for anything a local variable can not hold
 *  Example : instance:getData().opened = {}
 *  Notes   : Gone with the run
 ************************************************************************/

auto CLuaInstance::getData() -> sol::table
{
    return luautils::GetInstanceData(m_PLuaInstance);
}

void CLuaInstance::setProgress(uint32 progress)
{
    m_PLuaInstance->SetProgress(progress);
}

void CLuaInstance::setStage(uint32 stage)
{
    m_PLuaInstance->SetStage(stage);
}

void CLuaInstance::setLocalVar(const std::string& name, uint64_t value)
{
    m_PLuaInstance->SetLocalVar(name, value);
}

void CLuaInstance::fail()
{
    m_PLuaInstance->Fail();
}

auto CLuaInstance::failed() -> bool
{
    return m_PLuaInstance->Failed();
}

void CLuaInstance::complete()
{
    m_PLuaInstance->Complete();
}

auto CLuaInstance::completed() -> bool
{
    return m_PLuaInstance->Completed();
}

/************************************************************************
 *  Function: release()
 *  Purpose : Lets players out of a run that is won or lost
 *  Example : instance:release()
 *  Notes   : Only needed when the exit has manual_release
 ************************************************************************/

void CLuaInstance::release()
{
    m_PLuaInstance->release();
}

auto CLuaInstance::insertAlly(const std::string& name) -> CBaseEntity*
{
    return mobutils::InstantiateAlly(m_PLuaInstance->GetZone()->GetID(), name, m_PLuaInstance);
}

auto CLuaInstance::insertDynamicEntity(sol::table table) -> CBaseEntity*
{
    return luautils::GenerateDynamicEntity(m_PLuaInstance->GetZone(), m_PLuaInstance, std::move(table));
}

//==========================================================//

void CLuaInstance::Register()
{
    SOL_USERTYPE("CInstance", CLuaInstance);
    SOL_REGISTER("getName", CLuaInstance::getName);
    SOL_REGISTER("getZone", CLuaInstance::getZone);
    SOL_REGISTER("setLevelCap", CLuaInstance::setLevelCap);
    SOL_REGISTER("getChars", CLuaInstance::getChars);
    SOL_REGISTER("getMobs", CLuaInstance::getMobs);
    SOL_REGISTER("getNpcs", CLuaInstance::getNpcs);
    SOL_REGISTER("getTimeLimit", CLuaInstance::getTimeLimit);
    SOL_REGISTER("setTimeLimit", CLuaInstance::setTimeLimit);
    SOL_REGISTER("setTimeLeft", CLuaInstance::setTimeLeft);
    SOL_REGISTER("getTimeLeft", CLuaInstance::getTimeLeft);
    SOL_REGISTER("getSettings", CLuaInstance::getSettings);
    SOL_REGISTER("getWarp", CLuaInstance::getWarp);
    SOL_REGISTER("getPlaces", CLuaInstance::getPlaces);
    SOL_REGISTER("setEntryPos", CLuaInstance::setEntryPos);
    SOL_REGISTER("spawnGroup", CLuaInstance::spawnGroup);
    SOL_REGISTER("despawnGroups", CLuaInstance::despawnGroups);
    SOL_REGISTER("getData", CLuaInstance::getData);
    SOL_REGISTER("getEntryPos", CLuaInstance::getEntryPos);
    SOL_REGISTER("getLevelCap", CLuaInstance::getLevelCap);
    SOL_REGISTER("getAssault", CLuaInstance::getAssault);
    SOL_REGISTER("getProgress", CLuaInstance::getProgress);
    SOL_REGISTER("getEntity", CLuaInstance::getEntity);
    SOL_REGISTER("setProgress", CLuaInstance::setProgress);
    SOL_REGISTER("getStage", CLuaInstance::getStage);
    SOL_REGISTER("setStage", CLuaInstance::setStage);
    SOL_REGISTER("fail", CLuaInstance::fail);
    SOL_REGISTER("failed", CLuaInstance::failed);
    SOL_REGISTER("complete", CLuaInstance::complete);
    SOL_REGISTER("completed", CLuaInstance::completed);
    SOL_REGISTER("release", CLuaInstance::release);
    SOL_REGISTER("insertAlly", CLuaInstance::insertAlly);
    SOL_REGISTER("insertDynamicEntity", CLuaInstance::insertDynamicEntity);
    SOL_REGISTER("getLocalVar", CLuaInstance::getLocalVar);
    SOL_REGISTER("setLocalVar", CLuaInstance::setLocalVar);
}

auto operator<<(std::ostream& os, const CLuaInstance& instance) -> std::ostream&
{
    const auto name = [&]
    {
        if (instance.m_PLuaInstance)
        {
            return instance.m_PLuaInstance->GetName();
        }

        return std::string("nullptr");
    }();

    return os << "CLuaInstance(" << name << ")";
}

//======================================================//
