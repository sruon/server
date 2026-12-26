-----------------------------------
-- Basic attacks of Lady Lilith
-- Family: Lady Lilith
-- Description: She has three instead of a normal attack. All knock back.
-- JP Wiki and BG Wiki: they are dark magical damage and ignore shadows.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    -- The second one only hits her target, about twice as hard.
    local fTP    = skill:getID() == xi.mobSkill.LADY_LILITH_ATTACK_2 and 3.0 or 1.5
    local params = {}

    params.baseDamage     = mob:getMainLvl() + 2
    params.fTP            = { fTP, fTP, fTP } -- TODO: Capture fTPs
    params.element        = xi.element.DARK
    params.attackType     = xi.attackType.MAGICAL
    params.damageType     = xi.damageType.DARK
    params.shadowBehavior = xi.mobskills.shadowBehavior.IGNORE_SHADOWS
    params.primaryMessage = xi.msg.basic.HIT_DMG

    local info = xi.mobskills.mobMagicalMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)
    end

    return info.damage
end

return mobskillObject
