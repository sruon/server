-----------------------------------
-- Subjugating Slash
-- Family: Lady Lilith
-- Description: Takes a share of max HP from everyone around her, whatever their damage reduction. Additional Effect: Knockback, resets enmity
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

-- JP Wiki: 37.5% to 75% by difficulty. The highest of 36828 captured hits on Very Easy was 1247.
-- JP Wiki and BG Wiki: only in front of her. The captures also have hits behind her.
local maxHPShare = 0.375

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local damage = math.floor(target:getMaxHP() * maxHPShare)

    target:takeDamage(damage, mob, xi.attackType.SPECIAL, xi.damageType.NONE)
    mob:resetEnmity(target)
    skill:setMsg(xi.msg.basic.DAMAGE)

    return damage
end

return mobskillObject
