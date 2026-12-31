/*
===========================================================================

  Copyright (c) 2024 LandSandBoat Dev Teams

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

#include "trustutils.h"

#include "common/utils.h"

#include <common/types/hash_map.h>

#include <algorithm>

#include "battleutils.h"
#include "data/datasets/trusts/dataset.h"
#include "data/loader.h"
#include "mobutils.h"
#include "utils/dataset_loader.h"

#include "grades.h"
#include "mob_spell_list.h"

#include "ai/ai_container.h"
#include "ai/controllers/trust_controller.h"
#include "ai/helpers/gambits_container.h"
#include "entities/trust_entity.h"
#include "items/item_weapon.h"
#include "mobskill.h"
#include "status_effect_container.h"
#include "weapon_skill.h"
#include "zone.h"

namespace
{

//
// Forward declarations
//

auto LoadTrust(CCharEntity* PMaster, uint32 TrustID) -> CTrustEntity*;
void LoadTrustStatsAndSkills(CTrustEntity* PTrust);

// every trust captured on retail sends Speed 62 and SpeedBase 50
constexpr uint8 kTrustSpeed          = 62;
constexpr uint8 kTrustAnimationSpeed = 50;

// A trust's dataset record, with its attributes merged over the species and its lists built.
struct TrustEntry
{
    xi::data::TrustData         record;
    xi::data::MobAttributesData attributes;
    CMobSpellList*              spellList{};
    xi::MobSkillList            skillList{};
};

HashMap<uint32, TrustEntry> g_PTrustData;

} // namespace

void trustutils::LoadTrustList()
{
    for (const auto& trust : xi::data::loadDataset<xi::data::datasets::trusts::Dataset>())
    {
        auto attributes = mobutils::GetSpeciesData(trust.Species).MobAttributes;
        xi::data::applyOverrides(attributes, trust.Attributes);

        auto* spellList = [&]() -> CMobSpellList*
        {
            if (trust.Spells.empty())
            {
                return nullptr;
            }

            return mobSpellList::AddMobSpellList(trust.Spells);
        }();

        const auto skillList = [&]
        {
            if (trust.Skills.empty())
            {
                return xi::MobSkillList::None;
            }

            return battleutils::AddMobSkillList(trust.Skills);
        }();

        g_PTrustData[std::to_underlying(trust.Id)] = TrustEntry{
            .record     = trust,
            .attributes = std::move(attributes),
            .spellList  = spellList,
            .skillList  = skillList,
        };
    }
}

auto trustutils::GetMessagePage(const uint32 TrustID) -> std::optional<uint8>
{
    const auto itr = g_PTrustData.find(TrustID);
    if (itr == g_PTrustData.end())
    {
        return std::nullopt;
    }

    return itr->second.record.MessagePage;
}

auto trustutils::SpawnTrust(CCharEntity* PMaster, uint32 TrustID) -> CTrustEntity*
{
    CTrustEntity* PTrust = LoadTrust(PMaster, TrustID);
    if (PTrust == nullptr)
    {
        return nullptr;
    }

    if (PMaster->PParty == nullptr)
    {
        PMaster->PParty = new CParty(PMaster);
        PMaster->PParty->MarkFormedByTrusts();
    }

    PMaster->PTrusts.insert(PMaster->PTrusts.end(), PTrust);
    PMaster->StatusEffectContainer->CopyConfrontationEffect(PTrust);
    PTrust->setBattleID(PMaster->getBattleID());

    if (PMaster->PBattlefield)
    {
        PTrust->PBattlefield = PMaster->PBattlefield;
    }

    if (PMaster->PInstance)
    {
        PTrust->PInstance = PMaster->PInstance;
    }

    PMaster->loc.zone->InsertTRUST(PTrust);
    PTrust->Spawn();

    PMaster->PParty->ReloadParty();

    return PTrust;
}

namespace
{

auto LoadTrust(CCharEntity* PMaster, uint32 TrustID) -> CTrustEntity*
{
    const auto itr = g_PTrustData.find(TrustID);
    if (itr == g_PTrustData.end())
    {
        ShowError(fmt::format("Could not look up trust data for id: {}", TrustID));
        return nullptr;
    }

    const auto& [record, attributes, spellList, skillList] = itr->second;

    auto* PTrust = new CTrustEntity(PMaster, std::to_underlying(record.Id), IsPassiveTrust{ record.Passive });

    PTrust->loc       = PMaster->loc;
    PTrust->m_OwnerID = EntityId(PMaster);

    // spawn me randomly around master
    PTrust->loc.p = nearPosition(PMaster->loc.p, CTrustController::SpawnDistance + (PMaster->PTrusts.size() * CTrustController::SpawnDistance), (float)M_PI);
    if (attributes.Look)
    {
        PTrust->look = look_t(attributes.Look->data());
    }

    PTrust->name = record.Name;

    PTrust->packetName     = record.DisplayName;
    PTrust->m_name_prefix  = attributes.NamePrefix.value_or(0);
    PTrust->m_Species      = record.Species;
    PTrust->m_MobSkillList = skillList;
    PTrust->baseSpeed      = record.Attributes.Speed.value_or(kTrustSpeed);
    PTrust->animationSpeed = record.Attributes.AnimationSpeed.value_or(kTrustAnimationSpeed);

    PTrust->UpdateSpeed();

    PTrust->status          = xi::Status::Normal;
    PTrust->modelSize       = attributes.ModelSize.value_or(0);
    PTrust->modelHitboxSize = attributes.Hitbox.value_or(0) / 10.0f;
    PTrust->m_EcoSystem     = mobutils::GetSpeciesData(record.Species).Ecosystem;

    PTrust->SetMJob(attributes.MainJob.value_or(xi::Job::NONE));
    PTrust->SetSJob(attributes.SubJob.value_or(xi::Job::NONE));

    // assume level matches master
    PTrust->SetMLevel(PMaster->GetMLevel());
    PTrust->SetSLevel(std::floor(PMaster->GetMLevel() / 2));

    for (const auto& [id, value] : attributes.Resists)
    {
        PTrust->setModifier(id, value);
    }

    for (const auto& [id, value] : attributes.Mods)
    {
        PTrust->addModifier(id, value);
    }

    for (const auto& [id, value] : attributes.MobMods)
    {
        PTrust->setMobMod(id, value);
    }

    LoadTrustStatsAndSkills(PTrust);

    // Use Mob formulas to work out base "weapon" damage, but scale down to reasonable values.
    // TODO: Verify trust base damage.
    const float  mobStyleDamage   = static_cast<float>(mobutils::GetBaseWeaponDamage(PTrust, SLOT_MAIN));
    const float  baseDamage       = mobStyleDamage * 0.5f;
    const float  damageMultiplier = static_cast<float>(attributes.DamageMultiplier.value_or(mobutils::kDefaultMobDamageMultiplier)) / 100.0f;
    const float  adjustedDamage   = baseDamage * damageMultiplier;
    const uint16 finalDamage      = static_cast<uint16>(std::max(adjustedDamage, 1.0f));
    const auto   combatSkill      = attributes.CombatSkill.value_or(xi::SkillType::None);
    const auto   combatDelay      = attributes.Delay.value_or(mobutils::kDefaultMobDelay);

    // Trust do not really have weapons, but they are modelled internally as
    // if they do.
    if (auto* mainWeapon = dynamic_cast<CItemWeapon*>(PTrust->m_Weapons[SLOT_MAIN]))
    {
        mainWeapon->setMaxHit(1);
        mainWeapon->setSkillType(combatSkill);

        mainWeapon->setDamage(finalDamage);
        mainWeapon->setDelay(combatDelay);
        mainWeapon->setBaseDelay(combatDelay);

        // Compute DPS so rune/enchantment calculations that rely on getDPS() return meaningful values for trusts.
        // Use damage per second: damage / (delay_seconds). Delay is stored in ms.
        if (mainWeapon->getDelay() > 0)
        {
            double dps = static_cast<double>(mainWeapon->getDamage()) / (static_cast<double>(mainWeapon->getDelay()) / 1000.0);
            mainWeapon->setDPS(dps);
        }
    }

    if (auto* subWeapon = dynamic_cast<CItemWeapon*>(PTrust->m_Weapons[SLOT_SUB]))
    {
        subWeapon->setDamage(finalDamage);
        subWeapon->setDelay(combatDelay);
        subWeapon->setBaseDelay(combatDelay);

        if (subWeapon->getDelay() > 0)
        {
            double dps = static_cast<double>(subWeapon->getDamage()) / (static_cast<double>(subWeapon->getDelay()) / 1000.0);
            subWeapon->setDPS(dps);
        }
    }

    if (auto* rangedWeapon = dynamic_cast<CItemWeapon*>(PTrust->m_Weapons[SLOT_RANGED]))
    {
        rangedWeapon->setDamage(finalDamage);
        rangedWeapon->setDelay(combatDelay);
        rangedWeapon->setBaseDelay(combatDelay);

        if (rangedWeapon->getDelay() > 0)
        {
            double dps = static_cast<double>(rangedWeapon->getDamage()) / (static_cast<double>(rangedWeapon->getDelay()) / 1000.0);
            rangedWeapon->setDPS(dps);
        }
    }

    if (auto* ammoWeapon = dynamic_cast<CItemWeapon*>(PTrust->m_Weapons[SLOT_AMMO]))
    {
        ammoWeapon->setDamage(finalDamage);
        ammoWeapon->setDelay(combatDelay);
        ammoWeapon->setBaseDelay(combatDelay);

        if (ammoWeapon->getDelay() > 0)
        {
            double dps = static_cast<double>(ammoWeapon->getDamage()) / (static_cast<double>(ammoWeapon->getDelay()) / 1000.0);
            ammoWeapon->setDPS(dps);
        }
    }

    // NOTE: Trusts don't really have weapons, and they don't really have combat skills. They only have
    // a damage type, and whether or not they are multi-hit. We handle this wrong everywhere.
    // To give any Trust multi-hit, you need to give them cmbSkill == xi::SkillType::HandToHand (1).
    if (combatSkill == xi::SkillType::HandToHand)
    {
        PTrust->m_dualWield = true;
    }

    if (spellList)
    {
        mobutils::SetSpellList(PTrust, spellList);
    }

    return PTrust;
}

void LoadTrustStatsAndSkills(CTrustEntity* PTrust)
{
    if (settings::get<uint8>("main.ENABLE_TRUST_ALTER_EGO_EXPO") > 0) // Alter Ego Expo HPP/MPP +50%, All Status Resistance +25%
    {
        PTrust->addModifier(xi::Mod::HPP, 50);
        PTrust->addModifier(xi::Mod::MPP, 50);
        PTrust->addModifier(xi::Mod::STATUSRES, 25);
    }

    xi::Job mJob = PTrust->GetMJob();
    xi::Job sJob = PTrust->GetSJob();
    uint8   mLvl = PTrust->GetMLevel();
    uint8   sLvl = PTrust->GetSLevel();

    // Helpers to map HP/MPScale around 100 to 1-7 grades
    // std::clamp doesn't play nice with uint8, so -> unsigned int
    auto mapRanges = [](unsigned int inputStart, unsigned int inputEnd, unsigned int outputStart, unsigned int outputEnd, unsigned int inputVal) -> unsigned int
    {
        unsigned int inputRange  = inputEnd - inputStart;
        unsigned int outputRange = outputEnd - outputStart;

        unsigned int output = (inputVal - inputStart) * outputRange / inputRange + outputStart;

        return std::clamp(output, outputStart, outputEnd);
    };

    auto scaleToGrade = [mapRanges](float input) -> unsigned int
    {
        unsigned int multipliedInput    = static_cast<unsigned int>(input * 100U);
        unsigned int reverseMappedGrade = mapRanges(70U, 140U, 1U, 7U, multipliedInput);
        unsigned int outputGrade        = std::clamp(7U - reverseMappedGrade, 1U, 7U);
        return outputGrade;
    };

    // HP/MP ========================
    // This is the same system as used in charutils.cpp, but modified
    // to use parts from data/ecosystems.yaml instead of hardcoded player
    // race tables.

    // http://ffxi-stat-calc.sourceforge.net/cgi-bin/ffxistats.cgi?mode=document

    // HP
    float raceStat  = 0;
    float jobStat   = 0;
    float sJobStat  = 0;
    int32 bonusStat = 0;

    int32 baseValueColumn   = 0;
    int32 scaleTo60Column   = 1;
    int32 scaleOver30Column = 2;
    int32 scaleOver60Column = 3;
    int32 scaleOver75Column = 4;
    int32 scaleOver60       = 2;
    // int32 scaleOver75       = 3;

    uint8 grade = 0;

    int32 mainLevelOver30     = std::clamp(mLvl - 30, 0, 30);
    int32 mainLevelUpTo60     = (mLvl < 60 ? mLvl - 1 : 59);
    int32 mainLevelOver60To75 = std::clamp(mLvl - 60, 0, 15);
    int32 mainLevelOver75     = (mLvl < 75 ? 0 : mLvl - 75);

    int32 mainLevelOver10           = (mLvl < 10 ? 0 : mLvl - 10);
    int32 mainLevelOver50andUnder60 = std::clamp(mLvl - 50, 0, 10);
    int32 mainLevelOver60           = (mLvl < 60 ? 0 : mLvl - 60);

    int32 subLevelOver10 = std::clamp(sLvl - 10, 0, 20);
    int32 subLevelOver30 = (sLvl < 30 ? 0 : sLvl - 30);

    grade = scaleToGrade(PTrust->HPscale);

    raceStat = grade::GetHPScale(grade, baseValueColumn) + (grade::GetHPScale(grade, scaleTo60Column) * mainLevelUpTo60) +
               (grade::GetHPScale(grade, scaleOver30Column) * mainLevelOver30) + (grade::GetHPScale(grade, scaleOver60Column) * mainLevelOver60To75) +
               (grade::GetHPScale(grade, scaleOver75Column) * mainLevelOver75);

    grade = grade::GetJobGrade(mJob, grade::Attribute::Hp);

    jobStat = grade::GetHPScale(grade, baseValueColumn) + (grade::GetHPScale(grade, scaleTo60Column) * mainLevelUpTo60) +
              (grade::GetHPScale(grade, scaleOver30Column) * mainLevelOver30) + (grade::GetHPScale(grade, scaleOver60Column) * mainLevelOver60To75) +
              (grade::GetHPScale(grade, scaleOver75Column) * mainLevelOver75);

    bonusStat = (mainLevelOver10 + mainLevelOver50andUnder60) * 2;

    if (sLvl > 0)
    {
        grade = grade::GetJobGrade(sJob, grade::Attribute::Hp);

        sJobStat = grade::GetHPScale(grade, baseValueColumn) + (grade::GetHPScale(grade, scaleTo60Column) * (sLvl - 1)) +
                   (grade::GetHPScale(grade, scaleOver30Column) * subLevelOver30) + subLevelOver30 + subLevelOver10;
    }

    auto hpMultiplierTrust = settings::get<float>("map.ALTER_EGO_HP_MULTIPLIER");
    hpMultiplierTrust      = (hpMultiplierTrust >= 0.1f && hpMultiplierTrust <= 2.0f) ? hpMultiplierTrust : 1.0f;
    PTrust->health.maxhp   = (int16)((raceStat + jobStat + bonusStat + sJobStat) * hpMultiplierTrust);

    // MP
    raceStat = 0;
    jobStat  = 0;
    sJobStat = 0;

    grade = scaleToGrade(PTrust->MPscale);

    if (grade::GetJobGrade(mJob, grade::Attribute::Mp) == 0)
    {
        if (grade::GetJobGrade(sJob, grade::Attribute::Mp) != 0 && sLvl > 0)
        {
            raceStat = (grade::GetMPScale(grade, 0) + grade::GetMPScale(grade, scaleTo60Column) * (sLvl - 1)) / settings::get<uint8>("map.SJ_MP_DIVISOR");
        }
    }
    else
    {
        raceStat = grade::GetMPScale(grade, 0) + grade::GetMPScale(grade, scaleTo60Column) * mainLevelUpTo60 +
                   grade::GetMPScale(grade, scaleOver60) * mainLevelOver60;
    }

    grade = grade::GetJobGrade(mJob, grade::Attribute::Mp);

    if (grade > 0)
    {
        jobStat = grade::GetMPScale(grade, 0) + grade::GetMPScale(grade, scaleTo60Column) * mainLevelUpTo60 +
                  grade::GetMPScale(grade, scaleOver60) * mainLevelOver60;
    }

    if (sLvl > 0)
    {
        grade    = grade::GetJobGrade(sJob, grade::Attribute::Mp);
        sJobStat = grade::GetMPScale(grade, 0) + grade::GetMPScale(grade, scaleTo60Column);
    }

    auto mpMultiplierTrust = settings::get<float>("map.ALTER_EGO_MP_MULTIPLIER");
    mpMultiplierTrust      = (mpMultiplierTrust >= 0.1f && mpMultiplierTrust <= 2.0f) ? mpMultiplierTrust : 1.0f;
    PTrust->health.maxmp   = (int16)((raceStat + jobStat + sJobStat) * mpMultiplierTrust);

    PTrust->health.tp = 0;
    PTrust->UpdateHealth();
    PTrust->health.hp = PTrust->GetMaxHP();
    PTrust->health.mp = PTrust->GetMaxMP();

    // Stats ========================
    uint16 fSTR = mobutils::GetBaseToRank(PTrust->strRank, mLvl);
    uint16 fDEX = mobutils::GetBaseToRank(PTrust->dexRank, mLvl);
    uint16 fVIT = mobutils::GetBaseToRank(PTrust->vitRank, mLvl);
    uint16 fAGI = mobutils::GetBaseToRank(PTrust->agiRank, mLvl);
    uint16 fINT = mobutils::GetBaseToRank(PTrust->intRank, mLvl);
    uint16 fMND = mobutils::GetBaseToRank(PTrust->mndRank, mLvl);
    uint16 fCHR = mobutils::GetBaseToRank(PTrust->chrRank, mLvl);

    uint16 mSTR = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetMJob(), grade::Attribute::Str), mLvl);
    uint16 mDEX = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetMJob(), grade::Attribute::Dex), mLvl);
    uint16 mVIT = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetMJob(), grade::Attribute::Vit), mLvl);
    uint16 mAGI = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetMJob(), grade::Attribute::Agi), mLvl);
    uint16 mINT = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetMJob(), grade::Attribute::Int), mLvl);
    uint16 mMND = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetMJob(), grade::Attribute::Mnd), mLvl);
    uint16 mCHR = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetMJob(), grade::Attribute::Chr), mLvl);

    uint16 sSTR = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetSJob(), grade::Attribute::Str), sLvl);
    uint16 sDEX = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetSJob(), grade::Attribute::Dex), sLvl);
    uint16 sVIT = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetSJob(), grade::Attribute::Vit), sLvl);
    uint16 sAGI = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetSJob(), grade::Attribute::Agi), sLvl);
    uint16 sINT = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetSJob(), grade::Attribute::Int), sLvl);
    uint16 sMND = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetSJob(), grade::Attribute::Mnd), sLvl);
    uint16 sCHR = mobutils::GetBaseToRank(grade::GetJobGrade(PTrust->GetSJob(), grade::Attribute::Chr), sLvl);

    if (sLvl > 15)
    {
        sSTR /= 2;
        sDEX /= 2;
        sAGI /= 2;
        sINT /= 2;
        sMND /= 2;
        sCHR /= 2;
        sVIT /= 2;
    }
    else
    {
        sSTR = 0;
        sDEX = 0;
        sAGI = 0;
        sINT = 0;
        sMND = 0;
        sCHR = 0;
        sVIT = 0;
    }

    auto statMultiplier = settings::get<float>("map.ALTER_EGO_STAT_MULTIPLIER");
    statMultiplier      = (statMultiplier >= 0.1f && statMultiplier <= 2.0f) ? statMultiplier : 1.0f;
    PTrust->stats.STR   = static_cast<uint16>((fSTR + mSTR + sSTR) * statMultiplier);
    PTrust->stats.DEX   = static_cast<uint16>((fDEX + mDEX + sDEX) * statMultiplier);
    PTrust->stats.VIT   = static_cast<uint16>((fVIT + mVIT + sVIT) * statMultiplier);
    PTrust->stats.AGI   = static_cast<uint16>((fAGI + mAGI + sAGI) * statMultiplier);
    PTrust->stats.INT   = static_cast<uint16>((fINT + mINT + sINT) * statMultiplier);
    PTrust->stats.MND   = static_cast<uint16>((fMND + mMND + sMND) * statMultiplier);
    PTrust->stats.CHR   = static_cast<uint16>((fCHR + mCHR + sCHR) * statMultiplier);

    // Skills =======================
    for (int i = static_cast<int>(xi::SkillType::DivineMagic); i <= static_cast<int>(xi::SkillType::BlueMagic); i++)
    {
        uint16 maxSkill = battleutils::GetMaxSkill((xi::SkillType)i, mJob, std::min<uint8>(mLvl, 99));
        if (maxSkill != 0)
        {
            PTrust->WorkingSkills.skill[i] = static_cast<uint16>(maxSkill * settings::get<float>("map.ALTER_EGO_SKILL_MULTIPLIER"));
        }
        else // if the mob is WAR/BLM and can cast spell
        {
            // set skill as high as main level, so their spells won't get resisted
            uint16 maxSubSkill = battleutils::GetMaxSkill((xi::SkillType)i, sJob, std::min<uint8>(mLvl, 99));

            if (maxSubSkill != 0)
            {
                PTrust->WorkingSkills.skill[i] = static_cast<uint16>(maxSubSkill * settings::get<float>("map.ALTER_EGO_SKILL_MULTIPLIER"));
            }
        }
    }

    for (int i = static_cast<int>(xi::SkillType::HandToHand); i <= static_cast<int>(xi::SkillType::Staff); i++)
    {
        uint16 maxSkill = battleutils::GetMaxSkill(static_cast<uint8>(i), std::min<uint8>(mLvl, 99));
        if (maxSkill != 0)
        {
            PTrust->WorkingSkills.skill[i] = static_cast<uint16>(maxSkill * settings::get<float>("map.ALTER_EGO_SKILL_MULTIPLIER"));
        }
    }

    PTrust->addModifier(xi::Mod::DEF, mobutils::GetBaseSkill(PTrust, PTrust->defRank));
    PTrust->addModifier(xi::Mod::EVA, mobutils::GetBaseSkill(PTrust, PTrust->evaRank));
    PTrust->addModifier(xi::Mod::ATT, mobutils::GetBaseSkill(PTrust, PTrust->attRank));
    PTrust->addModifier(xi::Mod::ACC, mobutils::GetBaseSkill(PTrust, PTrust->accRank));

    PTrust->addModifier(xi::Mod::RATT, mobutils::GetBaseSkill(PTrust, PTrust->attRank));
    PTrust->addModifier(xi::Mod::RACC, mobutils::GetBaseSkill(PTrust, PTrust->accRank));

    // Natural magic evasion
    PTrust->addModifier(xi::Mod::MEVA, mobutils::GetMagicEvasion(PTrust));

    // Add traits for sub and main
    battleutils::AddTraits(PTrust, traits::GetTraits(mJob), mLvl);
    battleutils::AddTraits(PTrust, traits::GetTraits(sJob), sLvl);

    mobutils::SetupJob(PTrust);

    // Skills
    using namespace gambits;
    auto* controller = dynamic_cast<CTrustController*>(PTrust->PAI->GetController());

    if (!controller)
    {
        ShowWarning("trustutils::LoadTrustStatsAndSkills() - Trust Controller was null.");
        return;
    }

    // Default TP selectors
    controller->m_GambitsContainer->tp_trigger = G_TP_TRIGGER::ASAP;
    controller->m_GambitsContainer->tp_select  = G_SELECT::RANDOM;

    auto skillList = battleutils::GetMobSkillList(PTrust->m_MobSkillList);
    for (const auto mobSkill : skillList)
    {
        const auto   skillId = std::to_underlying(mobSkill);
        TrustSkill_t skill;
        if (skillId <= 255) // Player WSs
        {
            CWeaponSkill* PWeaponSkill = battleutils::GetWeaponSkill(skillId);
            if (!PWeaponSkill)
            {
                ShowWarning("LoadTrustStatsAndSkills: Error loading WeaponSkill id %d for trust %s", skillId, PTrust->name);
                break;
            }

            skill = TrustSkill_t{
                G_REACTION::WS,
                skillId,
                PWeaponSkill->getSkillchains(),
                battleutils::isValidSelfTargetWeaponskill(skillId) ? xi::TargetType::Self : xi::TargetType::Enemy,
            };
        }
        else // MobSkills
        {
            CMobSkill* PMobSkill = battleutils::GetMobSkill(mobSkill);
            if (!PMobSkill)
            {
                ShowWarning("LoadTrustStatsAndSkills: Error loading MobSkill id %d for trust %s", skillId, PTrust->name);
                break;
            }
            skill = {
                G_REACTION::MS,
                skillId,
                PMobSkill->getSkillchains(),
                PMobSkill->getValidTargets(),
            };

            controller->m_GambitsContainer->tp_skills.emplace_back(skill);
        }

        // Only get access to skills that produce Lv3 SCs after Lv60
        bool canFormLv3Skillchain = std::ranges::any_of(skill.skillchains, [](const xi::SkillchainType property)
                                                        {
                                                            return property >= xi::SkillchainType::Gravitation;
                                                        });

        // Special case for Zeid II and others who only have Lv3+ skills
        bool onlyHasLv3Skillchains = canFormLv3Skillchain && controller->m_GambitsContainer->tp_skills.empty();

        if (!canFormLv3Skillchain || PTrust->GetMLevel() >= 60 || onlyHasLv3Skillchains)
        {
            controller->m_GambitsContainer->tp_skills.emplace_back(skill);
        }
    }
}

} // namespace
