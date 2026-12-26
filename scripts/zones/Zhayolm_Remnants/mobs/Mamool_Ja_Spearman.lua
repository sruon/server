-----------------------------------
-- Area: Zhayolm Remnants
-- MOB: Mamool Ja Spearman (DRG)
-----------------------------------
-- mixins = { require('scripts/mixins/master') }
-----------------------------------

---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    local instance = mob:getInstance()
--[[
    local mobID    = mob:getID()

    if mobID >= 17076358 then
        mob:setPet(GetMobByID(mobID + 3, instance))
    else
        mob:setPet(GetMobByID(mobID + 1, instance))
    end
]]
    if instance and instance:getStage() == 2 then
        mob:addListener('TREASUREPOOL', 'SPEARMAN_ADDED_DROPS', function(mobArg, target, itemid)
            target:addTreasure(itemid, mobArg)
        end)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    if
        (optParams.isKiller or optParams.noKiller) and
        mob:getInstance():getStage() == 2
    then
        xi.salvage.spawnTempChest(mob,
        {
            rate = 1000,
            itemID_1 = xi.item.DUSTY_POTION,
            itemAmount_1 = 10,
        })
    end
end

return entity
