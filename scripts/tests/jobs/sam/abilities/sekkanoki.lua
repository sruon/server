describe('Sekkanoki', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.SAM, level = 75 })
        mob    = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(true)
        player:setUnkillable(true)

        player:setSkillLevel(xi.skill.GREAT_KATANA, 200)
        player:addItem(xi.item.TACHI)
        player:equipItem(xi.item.TACHI, nil, xi.slot.MAIN)
        player:setMod(xi.mod.TP_BONUS, 500)
        player.actions:engage(mob)
        xi.test.world:tickEntity(player)
        player:lookAt(mob:getPos())
    end)

    after_each(function()
        mob:despawn()
    end)

    it('applies TP Bonus to a weapon skill without Sekkanoki', function()
        local ws = spy('xi.weaponskills.doPhysicalWeaponskill')

        player:setTP(1000)
        player.actions:useWeaponskill(mob, xi.weaponskill.TACHI_ENPI)
        xi.test.world:tickEntity(player)

        ws:called(1)
        local tp = ws.calls[1].args[5]
        assert(tp == 1500, string.format('Tachi: Enpi used %d TP, expected 1500', tp))
    end)

    it('ignores TP Bonus on the weapon skill it affects', function()
        player.actions:useAbility(player, xi.jobAbility.SEKKANOKI)
        xi.test.world:tickEntity(player)
        player.assert:hasEffect(xi.effect.SEKKANOKI)

        local ws = spy('xi.weaponskills.doPhysicalWeaponskill')

        player:setTP(2000)
        player.actions:useWeaponskill(mob, xi.weaponskill.TACHI_ENPI)
        xi.test.world:tickEntity(player)

        ws:called(1)
        local tp = ws.calls[1].args[5]
        assert(tp == 1000, string.format('Tachi: Enpi under Sekkanoki used %d TP, expected 1000', tp))
    end)
end)
