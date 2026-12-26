-----------------------------------
-- Area: Walk of Echoes [P1]
--  Mob: Dark Gyves
-- They stand still. The ones around the field strike from the instance script.
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    mob:setAutoAttackEnabled(false)
end

return entity
