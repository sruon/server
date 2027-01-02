-----------------------------------
-- Armor storage, checked against retail captures.
-----------------------------------

describe('Armor storage', function()
    it('returns Iron Chainmail for the first line of the level 24 to 30 menu', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.AHT_URHGAN_WHITEGATE })
        player:addKeyItem(xi.keyItem.IRON_CHAINMAIL_CLAIM_SLIP)
        player:setGil(1000)

        player.entities:gotoAndTrigger('Hajawaa', { eventId = 704, updates = { 16 }, finishOption = 16 })

        player.assert:hasItem(xi.item.IRON_MASK)
        player.assert.no:hasKI(xi.keyItem.IRON_CHAINMAIL_CLAIM_SLIP)
        player.assert:hasGil(850)
    end)
end)
