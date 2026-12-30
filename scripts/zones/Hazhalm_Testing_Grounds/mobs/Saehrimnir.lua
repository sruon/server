-----------------------------------
-- Area: Hazhalm Testing Grounds
--   NM: Saehrimnir (Einherjar; Special mob)
-- Notes: Saehrimnir sometimes lowers the delay of the regular mobs that are up by 25% when left to despawn.
-- Bosses and later waves are not affected.
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.ROAM_COOL, 8)
    mob:setMobMod(xi.mobMod.ROAM_DISTANCE, 60)
    mob:setMobMod(xi.mobMod.ROAM_RATE, 5)
end

entity.onMobSpawn = function(mob)
    -- Despawn special mob after 5 minutes
    mob:timer(300 * 1000, function(m)
        if m and m:isSpawned() then
            DespawnMob(m:getID())
        end
    end)

    -- Despawn triggers the buff effects
    mob:addListener('DESPAWN', 'EINHERJAR_DESPAWN', xi.einherjar.onSpecialMobDespawn)

    -- Generic engage handler
    mob:addListener('ENGAGE', 'EINHERJAR_ENGAGE', xi.einherjar.onMobEngage)
end

entity.onMobDeath = function(mob, player, isKiller)
    -- Defeating Saehrimnir will not trigger the despawn buff
    mob:removeListener('EINHERJAR_DESPAWN')
end

return entity
