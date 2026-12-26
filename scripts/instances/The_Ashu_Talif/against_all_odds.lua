-----------------------------------
-- COR AF3: Against All Odds
-- !instance 60 against_all_odds
-----------------------------------
local ID = zones[xi.zone.THE_ASHU_TALIF]
-----------------------------------
local content = Instance:new()

content.steps =
{
    { name = 'enemies' },
}

-- TODO: No source says what the rest of the party needs.
function content:canJoin(player)
    return true
end

function content:canRegister(player)
    return player:hasKeyItem(xi.keyItem.LIFE_FLOAT) and
        player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AGAINST_ALL_ODDS) == xi.questStatus.QUEST_ACCEPTED and
        xi.quest.getVar(player, xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AGAINST_ALL_ODDS, 'Prog') == 1
end

function content:onFirstEnter(player, instance)
    if player:hasKeyItem(xi.keyItem.LIFE_FLOAT) then
        player:messageSpecial(ID.text.FADES_INTO_NOTHINGNESS, xi.keyItem.LIFE_FLOAT)
        player:delKeyItem(xi.keyItem.LIFE_FLOAT)
    end

    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
end

function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        if
            player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AGAINST_ALL_ODDS) == xi.questStatus.QUEST_ACCEPTED and
            xi.quest.getVar(player, xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AGAINST_ALL_ODDS, 'Prog') == 1
        then
            xi.quest.setVar(player, xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AGAINST_ALL_ODDS, 'Prog', 2)
            xi.quest.setVar(player, xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AGAINST_ALL_ODDS, 'Wait', 0)
        end
    end
end

return content
