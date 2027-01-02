describe('Additional effect death', function()
    local death = xi.additionalEffect.procFunctions[xi.additionalEffect.procType.DEATH]

    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.ROLANBERRY_FIELDS, job = xi.job.DRK, level = 75 })
        mob    = player.entities:moveTo('Goblin_Pathfinder')
        mob:respawn()
        mob:setUnkillable(false)
    end)

    it('kills a mob without death resistance', function()
        mob:setMod(xi.mod.DEATHRES, 0)
        local _, msgID = death(player, mob, nil, { subEffect = 0 })
        assert(msgID == xi.msg.basic.ADDITIONAL_EFFECT_TARGET_FALLS_GROUND, string.format('message %d', msgID))
        mob.assert.no:isAlive()
    end)

    it('does nothing to a mob with full death resistance', function()
        mob:setMod(xi.mod.DEATHRES, 100)
        local _, msgID = death(player, mob, nil, { subEffect = 0 })
        assert(msgID == 0, string.format('message %d', msgID))
        mob.assert:isAlive()
    end)
end)
