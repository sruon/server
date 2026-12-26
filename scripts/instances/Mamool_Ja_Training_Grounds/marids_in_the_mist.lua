-----------------------------------
-- Assault: Marids in the Mist
-- !instance 66 marids_in_the_mist
-- Objective: Neutralize the marids
-- https://ffxiclopedia.fandom.com/wiki/Marids_in_the_Mist
--
-- Zimahd hands out one tranquilizer dart at a time. A marid that is hurt can be caught with it (scripts/items/thunderguard_dart.lua).
-- Killing one costs points.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'marids' },
}

function content:onCreated(instance, leader)
    instance:getData().killed = 0
end

-- A chigoe jumps off when it uses a move.
function content:onMobSpawn(instance, mob)
    if mob:getName() ~= 'Marid' then
        return
    end

    mob:addListener('WEAPONSKILL_STATE_EXIT', 'MARID_CHIGOE', function(mobArg, skillId, wasExecuted)
        local target   = mobArg:getTarget()
        local chigoeId = wasExecuted and target and instance:spawnGroup('chigoes', 1)[1]
        local chigoe   = chigoeId and GetMobByID(chigoeId, instance)
        if chigoe then
            chigoe:setPos(mobArg:getXPos(), mobArg:getYPos(), mobArg:getZPos())
            chigoe:updateEnmity(target)
        end
    end)
end

function content:onMobDefeated(instance, mob)
    if mob:getName() == 'Marid' and mob:getLocalVar('isCaught') == 0 then
        instance:getData().killed = instance:getData().killed + 1
    end
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Zimahd' then
        return
    end

    if npc:getInstance():completed() then
        npc:showText(npc, ID.text.ZIMAHD_OFFSET + 3)
    elseif not self:giveTempItem(player, xi.item.THUNDERGUARD_DART) then
        npc:showText(npc, ID.text.ZIMAHD_OFFSET + 1)
    else
        npc:showText(npc, ID.text.ZIMAHD_OFFSET + (player:getLocalVar('hadDart') == 1 and 2 or 0))
        player:setLocalVar('hadDart', 1)
    end
end

function content:getPoints(instance)
    return math.floor((4000 - 400 * instance:getData().killed) / 3)
end

return content
