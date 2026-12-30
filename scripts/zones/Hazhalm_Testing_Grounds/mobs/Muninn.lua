-----------------------------------
-- Area: Hazhalm Testing Grounds
--   NM: Muninn (Einherjar; Special mob)
-- Notes: Muninn weakens the regular mobs that are up when defeated, in one random way:
--  - HP loss (3% to 10%)
--  - Increased delay (25% to 150%)
--  - Increased magic damage taken (20%)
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

    -- Death triggers the debuff effects
    mob:addListener('DEATH', 'EINHERJAR_DEATH', xi.einherjar.onSpecialMobDeath)

    -- Generic engage handler
    mob:addListener('ENGAGE', 'EINHERJAR_ENGAGE', xi.einherjar.onMobEngage)
end

return entity
