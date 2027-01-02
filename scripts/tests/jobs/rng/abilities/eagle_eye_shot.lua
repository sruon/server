describe('Eagle Eye Shot', function()
    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer(
        {
            zone  = xi.zone.QUFIM_ISLAND,
            job   = xi.job.RNG,
            level = 99,
        })

        player:masterJob()
        player:setMod(xi.mod.RACC, 1000)
        player:addItem(xi.item.POWER_BOW)
        player:addItem(xi.item.WOODEN_ARROW, 99)
        player:equipItem(xi.item.POWER_BOW)
        player:equipItem(xi.item.WOODEN_ARROW)

        mob = player.entities:get(17293357)
        mob:setSpawn(10.7, -20.4, -88.1)
        mob:respawn()
        mob.assert:isAlive()
        player.entities:moveTo(mob)
    end)

    it('removes its job point bonus after the shot', function()
        local jpLevel = player:getJobPointLevel(xi.jp.EAGLE_EYE_SHOT_EFFECT)
        assert(jpLevel == 20, string.format('Expected 20 job points, got %d', jpLevel))

        local wsDamageBefore = player:getMod(xi.mod.ALL_WSDMG_ALL_HITS)
        local mobHPBefore    = mob:getHP()

        player.actions:useAbility(mob, xi.jobAbility.EAGLE_EYE_SHOT)
        xi.test.world:tickEntity(player)

        assert(mob:getHP() < mobHPBefore, 'Eagle Eye Shot did not land')

        local wsDamageAfter = player:getMod(xi.mod.ALL_WSDMG_ALL_HITS)
        assert(wsDamageAfter == wsDamageBefore, string.format('Weapon skill damage went from %d to %d', wsDamageBefore, wsDamageAfter))
    end)
end)
