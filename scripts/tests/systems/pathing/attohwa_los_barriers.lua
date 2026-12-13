-----------------------------------
-- Transparent barriers and line of sight in Attohwa Chasm
--
-- On retail, players cannot ranged attack the Flesh Eaters perched on the chasm
-- ledges. Part of the ledge lip is a transparent barrier (invisible wall) in the
-- collision mesh, so Attohwa Chasm carries the los_barrier_block zone flag and
-- LOS raycasts there treat barriers as solid. Everywhere else barriers stay
-- see-through, which keeps sight lines open across the Bostaunieux bridge banks.
--
-- The worm spot is a captured retail Flesh Eater position on the y 33.4 ledge.
-- The player spot is the walkable floor below it, where solid geometry leaves
-- the ray clear and only the invisible wall crosses it.
-----------------------------------

describe('Transparent barrier line of sight', function()
    it('blocks sight and ranged attacks across the Attohwa ledge barrier', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.ATTOHWA_CHASM, job = xi.job.THF, level = 99 })
        local mob = player.entities:get(16806051)
        mob:respawn()
        mob:clearPath()
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setPos(-66.94, 33.44, -116.41)

        player:setPos(-56.94, 38.44, -116.41)
        player:lookAt(mob:getPos())

        -- Precondition keeps the negative checks from passing vacuously.
        assert(player:canSee(mob, true), 'solid geometry alone should leave this pair visible')

        assert(not player:canSee(mob), 'the ledge barrier should block line of sight')

        player:addItem(xi.item.PLATOON_GUN)
        player:addItem(xi.item.BULLET, 99)
        player:equipItem(xi.item.PLATOON_GUN)
        player:equipItem(xi.item.BULLET)

        player.actions:rangedAttack(mob)
        xi.test.world:skipTime(6)

        local ammo = player:getEquippedItem(xi.slot.AMMO)
        assert(ammo:getQuantity() == 99, 'a shot at a worm behind the ledge barrier should be refused')
    end)

    it('keeps barriers see-through in a zone without the flag', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BOSTAUNIEUX_OUBLIETTE })

        local mob = nil
        for _, e in ipairs(player:getZone():queryEntitiesByName('Bloodsucker')) do
            if e:isSpawned() and e:getStatus() ~= xi.status.DISAPPEAR then
                mob = player.entities:get(e:getID())
                break
            end
        end

        assert(mob ~= nil, 'no spawned Bloodsucker found in Bostaunieux Oubliette')
        mob:respawn()
        mob:clearPath()
        mob:setPos(-112.607, -0.029, -56.711)

        player:setPos(-102.61, -1.03, -56.71)

        -- Precondition: a transparent barrier does cross this ray.
        assert(not player:canSee(mob, false), 'a barrier should cross the ray between the bridge banks')

        assert(player:canSee(mob), 'without the zone flag the barrier must stay see-through')
    end)
end)
