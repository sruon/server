-----------------------------------
-- Assault: Azure Ailments
-- !instance 66 azure_ailments
-- Objective: Gather pathological data
-- https://wiki.ffo.jp/html/8574.html
--
-- Garjham wants to see seven ailments. Three are enough, and the others pay extra.
-- TODO: The lindwurms, which give disease. They were in none of the captures.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

local event  = 136
local enough = 3

-- In the order of what Garjham says.
local ailments =
{
    xi.effect.DISEASE,
    xi.effect.SLOW,
    xi.effect.AMNESIA,
    xi.effect.BIO,
    xi.effect.STR_DOWN,
    xi.effect.ATTACK_DOWN,
    xi.effect.EVASION_DOWN,
}

function content:onCreated(instance, leader)
    instance:getData().reported = {}
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Garjham' then
        return
    end

    local instance = npc:getInstance()
    local data     = instance:getData()
    if not data.hasExplained then
        player:startEvent(event)
        return
    end

    local hasNew = false
    for index, ailment in ipairs(ailments) do
        if
            player:hasStatusEffect(ailment) and
            not utils.contains(index, data.reported)
        then
            hasNew = true
            table.insert(data.reported, index)
            npc:showText(npc, ID.text.GARJHAM_OFFSET + 2 + index)
        end
    end

    if #data.reported >= enough and not instance:completed() then
        npc:showText(npc, ID.text.GARJHAM_OFFSET + 10)
        instance:complete()
    elseif not hasNew then
        npc:showText(npc, ID.text.GARJHAM_OFFSET + 11, #data.reported)
    end
end

function content:onEventFinish(player, csid, option, npc)
    if csid == event then
        player:getInstance():getData().hasExplained = true
    end
end

function content:getPoints(instance)
    return math.floor((1500 + 300 * #instance:getData().reported) / 3)
end

return content
