describe('Spirit Link', function()
    ---@type CClientEntityPair
    local player

    before_each(function()
        player = xi.test.world:spawnPlayer(
            {
                job   = xi.job.DRG,
                level = 99,
                zone  = xi.zone.DRAGONS_AERY,
            })

        player.actions:useAbility(player, xi.jobAbility.CALL_WYVERN)
        xi.test.world:tickEntity(player)
        assert(player:getPet(), 'expected a wyvern')
    end)

    it('takes the whole HP cost from a stronger Stoneskin and does not heal', function()
        local wyvern = assert(player:getPet(), 'expected a wyvern')
        wyvern:setHP(wyvern:getMaxHP() / 2)

        player:setHP(player:getMaxHP() / 2)
        player:addStatusEffect(xi.effect.STONESKIN, { power = 1000, duration = 300, origin = player })

        local hpBefore = player:getHP()
        player.actions:useAbility(player, xi.jobAbility.SPIRIT_LINK)
        xi.test.world:tickEntity(player)

        local stoneskin = player:getStatusEffect(xi.effect.STONESKIN)

        assert(player:getHP() == hpBefore, string.format('expected HP to stay at %d, got %d', hpBefore, player:getHP()))
        assert(stoneskin, 'expected Stoneskin to remain')
        assert(stoneskin:getPower() < 1000, string.format('expected Stoneskin to pay the cost, power=%d', stoneskin:getPower()))
    end)
end)
