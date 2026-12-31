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

#include <bitset>

#include <array>

#include "common/cbasetypes.h"
#include "data/enums/element.h"
#include "data/enums/skill_type.h"
#include "data/enums/skillchain_type.h"
#include "data/enums/ws_unlock.h"

#include "entities/battle_entity.h"
#include "enums/action/animation.h"

#define MAX_WEAPONSKILL_ID 256

class CWeaponSkill
{
public:
    CWeaponSkill(uint16 id);

    auto getID() const -> uint16;
    auto hasJob(xi::Job job) const -> bool;
    auto getSkillLevel() const -> uint16;
    auto getRange() const -> float;
    auto getElement() const -> xi::Element;
    auto isElemental() const -> bool;

    auto isAoE() const -> bool;
    auto mainOnly() const -> bool; // can only be used as main job
    auto getAoe() const -> uint8;
    auto getRadius() const -> float;
    auto getAnimationId() const -> ActionAnimation;
    auto getAnimationTime() -> timer::duration;
    auto getType() const -> xi::SkillType;
    auto getUnlockId() const -> xi::WsUnlock;

    void setID(uint16 id);
    void setJobs(const std::bitset<MAX_JOBTYPE>& jobs);
    void setSkillLevel(uint16 level);
    void setRange(float range);
    void setElement(xi::Element element);
    void setSkillchains(const std::array<xi::SkillchainType, 3>& skillchains);
    void setAoe(uint8 aoe);
    void setRadius(float radius);
    void setAnimationId(uint8 id);
    void setAnimationTime(timer::duration time);
    void setType(xi::SkillType type);
    void setMainOnly(uint8 main);
    void setUnlockId(xi::WsUnlock id);

    auto getSkillchains() const -> const std::array<xi::SkillchainType, 3>&;

    auto getName() -> const std::string&;
    void setName(const std::string& name);

private:
    uint16                            m_ID;
    xi::SkillType                     m_TypeID{};
    std::bitset<MAX_JOBTYPE>          m_Jobs{};
    uint16                            m_Skilllevel;
    uint8                             m_AnimationId;
    timer::duration                   m_AnimationTime{};
    xi::Element                       m_Element{};
    std::array<xi::SkillchainType, 3> m_skillchains{};
    float                             m_Range;
    uint8                             m_AOE;
    float                             m_Radius{ 0 };
    uint8                             m_mainOnly;
    xi::WsUnlock                      m_unlockId{};

    std::string m_name;
};
