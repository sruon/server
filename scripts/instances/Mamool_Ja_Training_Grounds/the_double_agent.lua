-----------------------------------
-- Assault: The Double Agent
-- !instance 66 the_double_agent
-- Objective: Apprehend the spy
-- https://ffxiclopedia.fandom.com/wiki/The_Double_Agent
--
-- One of the Qiqirn is a double agent. The others tell the truth about where they are, or nothing. The double agent lies.
-- Each wrong arrest costs points, and ends what that one has to say.
-- TODO: They walk around
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

-- Each has an event of their own.
local eventOffset = 107

local spyText =
{
    DISTANCE  = ID.text.SPY_OFFSET,
    DIRECTION = ID.text.SPY_OFFSET + 1, -- East, and on clockwise
    NEARNESS  = ID.text.SPY_OFFSET + 13,
    IGNORANCE = ID.text.SPY_OFFSET + 17,
}

-- Yalms
local nearness = { 20, 60, 150, math.huge }

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.agent    = utils.randomEntry(self:findAll(instance, 'Qiqirn_Spy')):getID()
    data.arrested = {}
    data.mistakes = 0
end

local function answer(player, npc)
    local instance  = npc:getInstance()
    local data      = instance:getData()
    local agent     = GetNPCByID(data.agent, instance)
    local direction = math.randomInt(0, 7)
    local distance  = math.randomInt(10, 200)

    if npc:getID() ~= data.agent then
        distance  = npc:checkDistance(agent)
        direction = math.floor(npc:getWorldAngle(agent) / 32 + 0.5) % 8
    end

    local kind = math.randomInt(1, 4)
    if kind == 1 then
        npc:showText(npc, spyText.DISTANCE, distance)
    elseif kind == 2 then
        npc:showText(npc, spyText.DIRECTION + direction)
    elseif kind == 3 then
        for index, yalms in ipairs(nearness) do
            if distance <= yalms then
                npc:showText(npc, spyText.NEARNESS + index - 1)
                break
            end
        end
    else
        npc:showText(npc, spyText.IGNORANCE + math.randomInt(0, 3))
    end
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Qiqirn_Spy' then
        return
    end

    if npc:getInstance():completed() then
        npc:showText(npc, ID.text.SPY_CAUGHT + 2)
    elseif npc:getInstance():getData().arrested[npc:getID()] then
        npc:showText(npc, ID.text.SPY_CAUGHT + 1)
    else
        player:startEvent(npc:getID() - ID.npc.QIQIRN_SPY + eventOffset)
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    if
        instance:completed() or
        npc:getName() ~= 'Qiqirn_Spy'
    then
        return
    end

    local data = instance:getData()
    if option == 2 then
        answer(player, npc)
    elseif option == 1 and not data.arrested[npc:getID()] then
        data.arrested[npc:getID()] = true

        if npc:getID() == data.agent then
            npc:showText(npc, ID.text.SPY_CAUGHT)
            instance:complete()
        else
            data.mistakes = data.mistakes + 1
            npc:showText(npc, ID.text.SPY_CAUGHT - 1)
        end
    end
end

-- 1,132 with one mistake in the capture.
function content:getPoints(instance)
    return math.max(1200 - 68 * instance:getData().mistakes, 0)
end

return content
