local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Instances', function()
    after_each(scriptErrors.assertNoneInInstances)

    it('Waking the Colossus spawns Alexander', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS })

        player:createInstance(xi.zone.NYZUL_ISLE, 'waking_the_colossus')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getName() == 'waking_the_colossus')

        for _, mob in pairs(instance:getMobs()) do
            if mob:getName() == 'Alexander_WTC' then
                return
            end
        end

        assert(false, 'Alexander_WTC not spawned')
    end)

    it('respawns an instanced mob after its timer expires', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS })

        player:createInstance(xi.zone.NYZUL_ISLE, 'waking_the_colossus')
        xi.test.world:tick(xi.tick.TIME)

        local image
        for _, mob in pairs(player:getInstance():getMobs()) do
            if mob:getName() == 'Alexander_Image' then
                image = player.entities:get(mob)
                break
            end
        end

        assert(image, 'Alexander_Image not found')
        image:spawn()

        -- an empty instance is cleaned up before the timer expires
        player:setPos(0, 0, 0, 0, xi.zone.NYZUL_ISLE)
        xi.test.world:tick()
        player.assert:inZone(xi.zone.NYZUL_ISLE)

        image:setRespawnTime(300)
        image:despawn()
        image.assert.no:isSpawned()

        xi.test.world:skipTime(305)
        xi.test.world:tick(xi.tick.SPAWN)

        image.assert:isSpawned()
    end)
end)
