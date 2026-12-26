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

#include "common/cbasetypes.h"
#include "data/enums/zone.h"

#include <sol/forward.hpp>

#include <string>

class CBaseEntity;
class CLuaBaseEntity;
class CLuaZone;
class CInstance;

class CLuaInstance
{
    CInstance* m_PLuaInstance;

public:
    CLuaInstance(CInstance*);

    auto GetInstance() const -> CInstance*
    {
        return m_PLuaInstance;
    }

    friend auto operator<<(std::ostream& out, const CLuaInstance& instance) -> std::ostream&;

    auto getName() -> const std::string&;
    auto getZone() -> CLuaZone;
    auto getChars() -> sol::table;
    auto getMobs() -> sol::table;
    auto getNpcs() -> sol::table;
    auto getTimeLimit() -> uint32;
    auto getEntryPos() -> sol::table;
    auto getLevelCap() -> uint8;
    auto getAssault() -> sol::object;
    auto getProgress() -> uint32;
    auto getEntity(uint16 targid, const sol::object& filterObj) -> CBaseEntity*;
    auto getStage() -> uint32;
    auto getLocalVar(const std::string& name) -> uint64_t;

    void setLevelCap(uint8 cap);
    void setTimeLimit(uint32 seconds);
    void setTimeLeft(uint32 seconds);
    auto getTimeLeft() -> uint32;
    auto getSettings() -> sol::table;
    auto getWarp(const std::string& name) -> sol::table;
    auto getPlaces(const std::string& name) -> sol::table;
    void setEntryPos(const sol::table& at);
    auto spawnGroup(const std::string& name, sol::optional<uint8> count) -> sol::table;
    void despawnGroups();
    auto getData() -> sol::table;
    void setProgress(uint32 progress);
    void setStage(uint32 stage);
    void setLocalVar(const std::string& name, uint64_t value);

    void fail();
    auto failed() -> bool;
    void complete();
    auto completed() -> bool;
    void release();

    auto insertAlly(const std::string& name) -> CBaseEntity*;
    auto insertDynamicEntity(sol::table table) -> CBaseEntity*;

    auto operator==(const CLuaInstance& other) const -> bool
    {
        return this->m_PLuaInstance == other.m_PLuaInstance;
    }

    static void Register();
};
