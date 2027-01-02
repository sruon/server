describe('Inhibit TP', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.BLM, level = 75 })
        mob    = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(true)

        -- Keep the dAGI term at 1 so spell damage feeds exactly 100 TP
        mob:setMod(xi.mod.AGI, 500)
        mob:setTP(0)
    end)

    after_each(function()
        mob:despawn()
    end)

    it('lowers the TP a mob gains from spell damage by its power once', function()
        mob:addStatusEffect(xi.effect.INHIBIT_TP, { power = 25, duration = 60, origin = player })

        local spell = assert(GetSpell(xi.magic.spell.STONE), 'Stone should exist')
        mob:takeSpellDamage(player, spell, 100, xi.attackType.MAGICAL, xi.damageType.EARTH)

        assert(mob:getTP() == 75, string.format('Expected 75 TP with 25 Inhibit TP, got %d', mob:getTP()))
    end)

    it('lowers the TP gained from its own melee hits', function()
        local fullTP = xi.combat.tp.getSingleMeleeHitTPReturn(player)
        assert(fullTP > 0, 'Expected a melee hit to return TP')

        player:addStatusEffect(xi.effect.INHIBIT_TP, { power = 25, duration = 60, origin = mob })
        player:setTP(0)
        player:addTP(xi.combat.tp.getSingleMeleeHitTPReturn(player))

        local expected = math.floor(fullTP * 0.75)
        assert(player:getTP() == expected, string.format('Expected %d TP from a hit with 25 Inhibit TP, got %d', expected, player:getTP()))
    end)

    it('does not lower TP gained from Regain', function()
        player:addStatusEffect(xi.effect.INHIBIT_TP, { power = 25, duration = 60, origin = mob })
        player:setMod(xi.mod.REGAIN, 100)
        player:setTP(0)

        xi.test.world:skipTime(3)
        xi.test.world:tickEntity(player)

        assert(player:getTP() == 100, string.format('Expected 100 TP from one Regain tick, got %d', player:getTP()))
    end)
end)
