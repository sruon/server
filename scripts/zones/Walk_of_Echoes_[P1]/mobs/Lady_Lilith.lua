-----------------------------------
-- Area: Walk of Echoes [P1]
--  Mob: Lady Lilith
-- High-Tier Mission Battlefield: Maiden of the Dusk
-----------------------------------
local ID = zones[xi.zone.WALK_OF_ECHOES_P1]
-----------------------------------
---@type TMobEntity
local entity = {}

local basicAttacks = set{ xi.mobSkill.LADY_LILITH_ATTACK_1, xi.mobSkill.LADY_LILITH_ATTACK_2, xi.mobSkill.LADY_LILITH_ATTACK_3 }

entity.onMobInitialize = function(mob)
    mob:setMobSkillAttack(xi.mobSkillList.LADY_LILITH_ATTACK)
    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
end

entity.onMobEngage = function(mob, target)
    local instance = mob:getInstance()

    for _, gyveId in ipairs(ID.mob.RING_GYVES) do
        local gyve = GetMobByID(gyveId, instance)
        if gyve and not gyve:isSpawned() then
            SpawnMob(gyveId, instance)
            gyve:setUntargetable(true)
        end
    end
end

-- A gyve rises where her target stands some seconds after a TP move, until both are up.
entity.onMobWeaponSkill = function(mob, target, skill, action)
    -- This runs for everyone a move hits.
    if
        basicAttacks[skill:getID()] or
        target:getID() ~= skill:getPrimaryTargetID()
    then
        return
    end

    mob:timer(6000, function(mobArg)
        local instance = mobArg:getInstance()
        local victim   = mobArg:getTarget()
        if not mobArg:isAlive() or not victim then
            return
        end

        for _, gyveId in ipairs(ID.mob.SUMMONED_GYVES) do
            local gyve = GetMobByID(gyveId, instance)
            if gyve and not gyve:isSpawned() then
                gyve:setSpawn(victim:getXPos(), mobArg:getYPos(), victim:getZPos(), 64)
                SpawnMob(gyveId, instance)

                -- An aura only reaches those the mob hates.
                for _, player in pairs(instance:getChars()) do
                    gyve:addEnmity(player, 1, 1)
                end

                -- TODO: Capture power
                gyve:addStatusEffect(xi.effect.COLURE_ACTIVE, { power = 6, origin = gyve, tick = 3, subType = xi.effect.MAGIC_EVASION_DOWN, subPower = 30, tier = xi.auraTarget.ENEMIES, flag = xi.effectFlag.AURA })
                return
            end
        end
    end)
end

entity.onMobDeath = function(mob, player, optParams)
    mob:getInstance():complete()
end

return entity
