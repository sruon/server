-- Retail dragons do not turn to a melee target behind them. Breaths, Petro Eyes and the like
-- turn the dragon to its target when readied, Thornsong does not.
describe('Dragon facing', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local dragon

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.XARCABARD, job = xi.job.WAR, level = 99 })
        dragon = player.entities:moveTo('Shadow_Dragon')
        dragon:setMobMod(xi.mobMod.ROAM_COOL, 3600)

        local pos = dragon:getPos()
        dragon:setPos(pos.x, pos.y, pos.z, 0)
        dragon:clearPath()
        player:setPos(pos.x - 3, pos.y, pos.z)

        dragon:updateEnmity(player)
        for _ = 1, 5 do
            xi.test.world:tick()
        end
    end)

    it('does not turn to a melee target behind it', function()
        assert(dragon:isEngaged(), 'dragon should be engaged')
        assert(dragon:getPos().rot == 0, string.format('dragon turned to %d', dragon:getPos().rot))
    end)

    it('turns to its target when it readies Petro Eyes', function()
        dragon:useMobAbility(xi.mobSkill.PETRO_EYES, player)
        xi.test.world:tickEntity(dragon)

        assert(dragon:isFacing(player), 'dragon should face its target')
    end)

    it('does not turn when it readies Thornsong', function()
        dragon:useMobAbility(xi.mobSkill.THORNSONG_1, dragon)
        xi.test.world:tickEntity(dragon)

        assert(dragon:getPos().rot == 0, string.format('dragon turned to %d', dragon:getPos().rot))
    end)
end)
