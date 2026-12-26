local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('A mob that dies with no player around', function()
    after_each(function()
        scriptErrors.assertNone({ '/mobs/Goblin_' })
    end)

    it('runs its death script all the same', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.ROLANBERRY_FIELDS, level = 1 })
        local mob    = player.entities:get('Goblin_Pathfinder')
        if not mob:isSpawned() then
            mob:spawn()
        end

        mob:setHP(0)
        for _ = 1, 3 do
            xi.test.world:skipTime(1)
        end

        assert(not mob:isAlive(), 'It lives')
    end)
end)
