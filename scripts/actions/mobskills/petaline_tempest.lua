-----------------------------------
-- Petaline Tempest
-- Family: Lady Lilith
-- Description: Deals dark damage around her. Additional Effect: Max HP Down, Max MP Down, Max TP Down
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local params = {}

    params.baseDamage     = mob:getMainLvl() + 2
    params.fTP            = { 3.0, 3.0, 3.0 } -- TODO: Capture fTPs
    params.element        = xi.element.DARK
    params.attackType     = xi.attackType.MAGICAL
    params.damageType     = xi.damageType.DARK
    params.shadowBehavior = xi.mobskills.shadowBehavior.WIPE_SHADOWS

    local info = xi.mobskills.mobMagicalMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)

        -- TODO: Capture power
        xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.MAX_HP_DOWN, 25, 0, 60)
        xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.MAX_MP_DOWN, 25, 0, 60)
        xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.MAX_TP_DOWN, 25, 0, 60)
    end

    return info.damage
end

return mobskillObject
