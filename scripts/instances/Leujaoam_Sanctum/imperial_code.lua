-----------------------------------
-- Assault: Imperial Code
-- !instance 69 imperial_code
-- Objective: Retrieve the OGMA
-- https://wiki.ffo.jp/html/8562.html
--
-- Saizo, Oko and Danzo each leave something behind. The last one who falls has the OGMA.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'spies', exits = {} },
}

-- What they say when they are found, when they use a weapon skill, and at the end.
local lines =
{
    ['Danzo'] = { found = ID.text.DANZO_OFFSET, uses = { ID.text.DANZO_OFFSET + 2, ID.text.DANZO_OFFSET + 3 }, falls = ID.text.DANZO_OFFSET + 1 },
    ['Oko']   = { found = ID.text.OKO_OFFSET, uses = { ID.text.OKO_OFFSET + 2, ID.text.OKO_OFFSET + 3 }, falls = ID.text.OKO_OFFSET + 1 },
    ['Saizo'] = { found = ID.text.SAIZO_OFFSET, uses = { ID.text.SAIZO_OFFSET + 2, ID.text.SAIZO_OFFSET + 3 }, falls = ID.text.SAIZO_OFFSET + 1 },
}

function content:onMobSpawn(instance, mob)
    local spy = lines[mob:getName()]
    if not spy then
        return
    end

    mob:addListener('ENGAGE', 'SPY_FOUND', function(mobArg)
        if mobArg:getLocalVar('found') == 0 then
            mobArg:setLocalVar('found', 1)
            mobArg:showText(mobArg, spy.found)
        end
    end)

    mob:addListener('WEAPONSKILL_STATE_ENTER', 'SPY_USES', function(mobArg)
        mobArg:showText(mobArg, utils.randomEntry(spy.uses))
    end)
end

function content:onMobDefeated(instance, mob)
    local spy = lines[mob:getName()]
    if not spy then
        return
    end

    mob:showText(mob, spy.falls)

    local remains = GetNPCByID(ID.npc.REMAINS, instance)
    if remains then
        remains:setPos(mob:getXPos(), mob:getYPos(), mob:getZPos())
        remains:setStatus(xi.status.NORMAL)
    end
end

function content:onTrigger(player, npc)
    if npc:getID() ~= ID.npc.REMAINS then
        return
    end

    local instance = npc:getInstance()
    if not self:isStepDone(instance) then
        player:messageSpecial(ID.text.ONLY_JUNK)
        return
    end

    npc:setStatus(xi.status.DISAPPEAR)
    player:messageSpecial(ID.text.OGMA_FOUND)
    instance:complete()
end

return content
