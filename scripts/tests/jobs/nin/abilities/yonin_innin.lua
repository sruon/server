describe('Yonin and Innin', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.NIN, level = 99 })
        player:masterJob()
        mob = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(true)
        player:setUnkillable(true)
    end)

    after_each(function()
        mob:despawn()
    end)

    describe('Yonin', function()
        before_each(function()
            player.actions:useAbility(player, xi.jobAbility.YONIN)
            xi.test.world:tick()
            player.assert:hasEffect(xi.effect.YONIN)

            -- Ninja in front of the mob, both facing each other
            player:setPos(mob:getXPos() + 2, mob:getYPos(), mob:getZPos())
            player:lookAt(mob:getPos())
            mob:lookAt(player:getPos())
        end)

        it('raises the evasion of the ninja in front of the enemy', function()
            local _, evaBonus = xi.combat.physicalHitRate.getHitRateModifiers(mob, player, false, false)

            -- 30 from the effect, 2 per level from 20 job point levels
            assert(evaBonus == 70, string.format('ninja evasion bonus %d, expected 70', evaBonus))
        end)

        it('does not raise the evasion of the enemy', function()
            local _, evaBonus = xi.combat.physicalHitRate.getHitRateModifiers(player, mob, false, false)

            assert(evaBonus == 0, string.format('enemy evasion bonus %d, expected 0', evaBonus))
        end)
    end)

    describe('Innin', function()
        it('adds the job points of the ninja to accuracy from behind', function()
            player.actions:useAbility(player, xi.jobAbility.INNIN)
            xi.test.world:tick()
            player.assert:hasEffect(xi.effect.INNIN)

            -- Ninja behind the mob, facing its back
            player:setPos(mob:getXPos() + 2, mob:getYPos(), mob:getZPos())
            player:lookAt(mob:getPos())
            mob:lookAt(mob:getXPos() - 2, mob:getYPos(), mob:getZPos())

            local accBonus = xi.combat.physicalHitRate.getHitRateModifiers(player, mob, false, false)

            -- 30 from the effect, 1 per level from 20 job point levels
            assert(accBonus == 50, string.format('ninja accuracy bonus %d, expected 50', accBonus))
        end)
    end)
end)
