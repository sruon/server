describe('Souleater', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.DRK, level = 75 })
        mob    = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(true)
        player:setUnkillable(true)

        player:setSkillLevel(xi.skill.SCYTHE, 2000)
        player:addItem(xi.item.BRONZE_ZAGHNAL)
        player:equipItem(xi.item.BRONZE_ZAGHNAL, nil, xi.slot.MAIN)
        player.actions:engage(mob)
        xi.test.world:tickEntity(player)
    end)

    after_each(function()
        mob:despawn()
    end)

    it('does not take HP or deal damage on a weapon skill that misses', function()
        stub('xi.combat.physicalHitRate.getPhysicalHitRate', 0)
        player:addStatusEffect(xi.effect.SOULEATER, { power = 1, duration = 60, origin = player })
        player:setHP(player:getMaxHP())

        local ws       = spy('xi.weaponskills.doPhysicalWeaponskill')
        local playerHP = player:getHP()
        local mobHP    = mob:getHP()

        player:setTP(1000)
        player.actions:useWeaponskill(mob, xi.weaponskill.SLICE)
        xi.test.world:tickEntity(player)
        xi.test.world:skipTime(5)

        ws:called(1)
        assert(player:getHP() == playerHP, string.format('missed Slice took the player from %d to %d HP', playerHP, player:getHP()))
        assert(mob:getHP() == mobHP, string.format('missed Slice took the mob from %d to %d HP', mobHP, mob:getHP()))
    end)
end)
