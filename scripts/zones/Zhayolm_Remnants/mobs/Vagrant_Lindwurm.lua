-----------------------------------
-- Area: Zhayolm Remnants
-- MOB: Vagrant Lindwurm
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    mob:setDelay(750)
    mob:setMod(xi.mod.ATT, 100)
    mob:setMod(xi.mod.MAIN_DMG_RATING, -15)
end

return entity
