-----------------------------------
-- Assault: Bloody Rondo
-- !instance 69 bloody_rondo
-- Objective: Defeat the count
-- https://wiki.ffo.jp/html/8564.html
--
-- When he drinks from someone, a doppelganger comes up. It is gone after two minutes.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'count' },
}

local doppelgangerStays = 120

function content:onMobSpawn(instance, mob)
    if mob:getName() ~= 'Count_Dracula' then
        return
    end

    mob:addListener('ENGAGE', 'DRACULA_FOUND', function(mobArg)
        if mobArg:getLocalVar('found') == 0 then
            mobArg:setLocalVar('found', 1)
            mobArg:showText(mobArg, ID.text.DRACULA_OFFSET)
        end
    end)

    mob:addListener('WEAPONSKILL_STATE_EXIT', 'DRACULA_DRINKS', function(mobArg, skillId, wasExecuted)
        local target = mobArg:getTarget()
        if
            skillId ~= xi.mobSkill.NOSFERATUS_KISS or
            not wasExecuted or
            not target
        then
            return
        end

        mobArg:showText(mobArg, ID.text.DRACULA_OFFSET + 1)

        mobArg:timer(4000, function(mobArg2)
            local doppelgangerId = mobArg2:isAlive() and instance:spawnGroup('doppelganger')[1]
            local doppelganger   = doppelgangerId and GetMobByID(doppelgangerId, instance)
            if doppelganger then
                mobArg2:showText(mobArg2, ID.text.DRACULA_OFFSET + 2)
                doppelganger:setPos(target:getXPos(), target:getYPos(), target:getZPos())
                doppelganger:updateEnmity(target)
                doppelganger:timer(doppelgangerStays * 1000, function(doppelgangerArg)
                    DespawnMob(doppelgangerArg:getID(), instance)
                end)
            end
        end)
    end)
end

function content:onMobDefeated(instance, mob)
    if mob:getName() == 'Count_Dracula' then
        mob:showText(mob, ID.text.DRACULA_OFFSET + 3)
    end
end

return content
