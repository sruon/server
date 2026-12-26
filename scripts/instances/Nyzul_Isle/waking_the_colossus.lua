-----------------------------------
-- Waking the Colossus / Divine Interference
-- !instance 77 waking_the_colossus
-----------------------------------
local ID = zones[xi.zone.NYZUL_ISLE]
-----------------------------------
local content = Instance:new()

local quests =
{
    xi.quest.id.ahtUrhgan.WAKING_THE_COLOSSUS,
    xi.quest.id.ahtUrhgan.DIVINE_INTERFERENCE,
}

function content:canJoin(player)
    if not player:hasKeyItem(xi.keyItem.LIGHTNING_CELL) then
        return false
    end

    for _, questId in ipairs(quests) do
        if xi.quest.getVar(player, xi.questLog.AHT_URHGAN, questId, 'Prog') >= 3 then
            return true
        end
    end

    return false
end

function content:onFirstEnter(player, instance)
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
    player:delKeyItem(xi.keyItem.LIGHTNING_CELL)
    player:messageSpecial(ID.text.LIGHTNING_CELL_SPARKS, xi.keyItem.LIGHTNING_CELL)
end

function content:onProgress(instance, progress)
    if not self:isAnyAlive(instance, { 'Alexander_WTC' }) then
        instance:complete()
    end
end

function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        for _, questId in ipairs(quests) do
            if player:getQuestStatus(xi.questLog.AHT_URHGAN, questId) == xi.questStatus.QUEST_ACCEPTED then
                xi.quest.setVar(player, xi.questLog.AHT_URHGAN, questId, 'Prog', 4)
                break
            end
        end
    end
end

return content
