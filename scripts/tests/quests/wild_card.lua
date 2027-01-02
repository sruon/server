-----------------------------------
-- Wild Card (Windurst, Quest ID: 77)
-- Starts with Honoi-Gomoi in Windurst Waters !pos -195 -11 -120 238
-- Requires Windurst Fame 6 and completion of Crying Over Onions
-----------------------------------

describe('Quest: Wild Card', function()
    ---@type CClientEntityPair
    local player

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WINDURST_WATERS })
        player:setLevel(5)
        player:completeQuest(xi.questLog.WINDURST, xi.quest.id.windurst.CRYING_OVER_ONIONS)
    end)

    it('is not offered by Honoi-Gomoi at Windurst fame 5', function()
        player:setFame(xi.fameArea.WINDURST, xi.data.fame.rankPoints[5])

        player.entities:gotoAndTrigger('Honoi-Gomoi', { eventId = 779 })
        player.assert.no:hasQuest(xi.questLog.WINDURST, xi.quest.id.windurst.WILD_CARD)
    end)

    it('is offered by Honoi-Gomoi at Windurst fame 6', function()
        player:setFame(xi.fameArea.WINDURST, xi.data.fame.rankPoints[6])

        player.entities:gotoAndTrigger('Honoi-Gomoi', { eventId = 780 })
        player.assert:hasQuest(xi.questLog.WINDURST, xi.quest.id.windurst.WILD_CARD)
    end)
end)
