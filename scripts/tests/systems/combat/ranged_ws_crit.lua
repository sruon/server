-----------------------------------
-- TEST: Ranged weapon skill critical hit rate
--
-- Ranged critical hit rate comes from AGI against the target's AGI. DEX plays
-- no part, so a large DEX lead must not raise a ranged weapon skill's crit rate.
-----------------------------------
describe('Ranged weapon skill critical hit rate', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.RNG, level = 99 })
        mob    = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(true)
        player:setUnkillable(true)
    end)

    after_each(function()
        mob:setMod(xi.mod.AGI, 0)
        mob:despawn()
    end)

    it('ignores DEX', function()
        stub('xi.combat.physical.calculateTPfactor', 0)
        local rawDamage = spy('xi.weaponskills.calculateRawWSDmg')

        player:setSkillLevel(xi.skill.MARKSMANSHIP, 4000)
        player:addItem(xi.item.MARTIAL_GUN)
        player:addItem(xi.item.SILVER_BULLET, 99)
        player:equipItem(xi.item.MARTIAL_GUN)
        player:equipItem(xi.item.SILVER_BULLET)

        -- DEX far above the target's AGI, AGI far below it.
        player:setMod(xi.mod.DEX, 1000)
        mob:setMod(xi.mod.AGI, 500)
        assert(player:getStat(xi.mod.DEX) - mob:getStat(xi.mod.AGI) > 50, 'precondition: DEX should lead the target AGI by more than 50')
        assert(player:getStat(xi.mod.AGI) <= mob:getStat(xi.mod.AGI), 'precondition: AGI should not lead the target AGI')

        player.actions:engage(mob)
        xi.test.world:tickEntity(player)
        player:lookAt(mob:getPos())
        player:setTP(1000)
        player.actions:useWeaponskill(mob, xi.weaponskill.HEAVY_SHOT)
        xi.test.world:tickEntity(player)
        xi.test.world:skipTime(5)

        rawDamage:called(1)

        local critRate = rawDamage.calls[1].args[7].critRate
        assert(critRate == 0.05, string.format('Heavy Shot crit rate is %.2f, expected the 0.05 base', critRate))
    end)
end)
