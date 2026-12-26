-----------------------------------
-- Area: Zhayolm Remnants
-- MOB: Archaic Rampart
-----------------------------------
local ID = zones[xi.zone.ZHAYOLM_REMNANTS]
mixins = { require('scripts/mixins/families/rampart') }
-----------------------------------

---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    local mobID = mob:getID()

    mob:setMobMod(xi.mobMod.ROAM_DISTANCE, 0)
    mob:setMobMod(xi.mobMod.ROAM_TURNS, 0)
    mob:setLocalVar('spawnCount', 1)
    if
        utils.contains(mobID, utils.slice(ID.mob.ARCHAIC_RAMPART, 7, 9)) or
        utils.contains(mobID, utils.slice(ID.mob.ARCHAIC_RAMPART, 3, 5))
    then
        mob:setLocalVar('spawnOffset', 2)
        mob:setAggressive(false)
        mob:setMobMod(xi.mobMod.NO_LINK, 0)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    if not optParams.isKiller and not optParams.noKiller then
        return
    end

    local stage = mob:getInstance():getStage()
    local mobID = mob:getID()

    if
        stage == 3 or
        stage == 5 and mobID ~= ID.mob.ARCHAIC_RAMPART[6] and mobID ~= ID.mob.ARCHAIC_RAMPART[10]
    then
        xi.salvage.spawnTempChest(mob, { rate = 1000 })
    end
end

return entity
