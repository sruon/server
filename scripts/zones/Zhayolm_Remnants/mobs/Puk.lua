-----------------------------------
-- Area: Zhayolm Remnants
-- MOB: Puk
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    mob:setDelay(700)
    mob:setMod(xi.mod.ATT, 75)
    mob:setMod(xi.mod.MAIN_DMG_RATING, -18)
end

return entity
