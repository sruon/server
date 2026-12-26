-----------------------------------
-- Doomvoid
-- Family: Sandworms
-- Description: Swallows the alliance and takes it to another area. The Sandworm leaves.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return xi.sandworm.canSwallow(mob) and 0 or 1
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    skill:setMsg(xi.msg.basic.NONE)

    if target:isPC() then
        xi.sandworm.swallow(mob, target)
    end

    return 0
end

return mobskillObject
