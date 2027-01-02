describe('Ward', function()
    ---@type CClientEntityPair
    local player

    before_each(function()
        player = xi.test.world:spawnPlayer(
        {
            job = xi.job.RUN,
            level = 75,
        })
    end)

    local useVallationWithRunes = function(runeCount)
        for _ = 1, runeCount do
            player.actions:useAbility(player, xi.jobAbility.FLABRA)
            xi.test.world:tick()
            player:resetRecasts()
        end

        player.actions:useAbility(player, xi.jobAbility.VALLATION)
        xi.test.world:tick()
        player.assert:hasEffect(xi.effect.VALLATION)
    end

    it('is dispelled when used with two runes', function()
        useVallationWithRunes(2)

        assert(player:dispelStatusEffect() == xi.effect.VALLATION, 'Dispel should remove Vallation')
        player.assert.no:hasEffect(xi.effect.VALLATION)
    end)

    it('resists dispel when used with three runes', function()
        useVallationWithRunes(3)

        assert(player:dispelStatusEffect() == xi.effect.NONE, 'Dispel should find nothing to remove')
        player.assert:hasEffect(xi.effect.VALLATION)
    end)
end)
