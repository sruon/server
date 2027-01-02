-----------------------------------
-- The Immortal Lu Shang
--
-- Irmilant repairs a broken Lu Shang's rod for the rod, a piece of ancient lumber and two
-- light crystals.
--
-- Source: https://wiki.ffo.jp/html/10223.html
-----------------------------------
local questLog = xi.questLog.OUTLANDS
local questId  = xi.quest.id.outlands.THE_IMMORTAL_LU_SHANG

describe('Quest: The Immortal Lu Shang', function()
    ---@type CClientEntityPair
    local player

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.RABAO })
        player:addQuest(questLog, questId)
        player:addItem(xi.item.BROKEN_LU_SHANGS_FISHING_ROD)
        player:addItem(xi.item.PIECE_OF_ANCIENT_LUMBER)
        player:addItem(xi.item.LIGHT_CRYSTAL, 2)
    end)

    it('refuses the repair for one light crystal', function()
        player.actions:tradeNpc('Irmilant',
        {
            xi.item.BROKEN_LU_SHANGS_FISHING_ROD,
            xi.item.PIECE_OF_ANCIENT_LUMBER,
            { itemId = xi.item.LIGHT_CRYSTAL, quantity = 1 },
        })

        player.events:expectNotInEvent()
        player.assert:hasItem(xi.item.BROKEN_LU_SHANGS_FISHING_ROD)
        assert(player:getQuestStatus(questLog, questId) == xi.questStatus.QUEST_ACCEPTED, 'quest completed')
    end)

    it('repairs the rod for two light crystals', function()
        player.actions:tradeNpc('Irmilant',
        {
            xi.item.BROKEN_LU_SHANGS_FISHING_ROD,
            xi.item.PIECE_OF_ANCIENT_LUMBER,
            { itemId = xi.item.LIGHT_CRYSTAL, quantity = 2 },
        }, { eventId = 78, finishOption = 0 })

        player.assert:hasItem(xi.item.LU_SHANGS_FISHING_ROD)
        assert(player:getItemCount(xi.item.LIGHT_CRYSTAL) == 0, 'light crystals were kept')
        assert(player:getQuestStatus(questLog, questId) == xi.questStatus.QUEST_COMPLETED, 'quest not completed')
    end)
end)
