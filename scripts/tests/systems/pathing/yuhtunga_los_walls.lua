-----------------------------------
-- Line of sight through solid walls in mesh blocks with the block flag set
--
-- The ruins in Yuhtunga Jungle are solid walls whose mesh blocks carry the block
-- header flag but no transparent barrier triangles. Only triangles with their own
-- barrier bit are see-through, so these walls must block line of sight.
--
-- The two spots sit on open ground on either side of a ruin wall west of the
-- Goblin camp, 8 yalms apart, with the wall halfway between them.
-----------------------------------

describe('Yuhtunga Jungle ruin wall line of sight', function()
    local westOfWall = { x = -248.0, y = 0.0, z = 482.0 }
    local eastOfWall = { x = -240.0, y = 0.0, z = 482.0 }
    local southWest  = { x = -248.0, y = 0.0, z = 474.0 }

    ---@type CClientEntityPair
    local player = nil
    local mob    = nil

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.YUHTUNGA_JUNGLE })
        mob    = player.entities:get(17281032) -- Yuhtunga Mandragora
        mob:respawn()
        mob:clearPath()
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setPos(westOfWall.x, westOfWall.y, westOfWall.z)
    end)

    it('sees a player on the same side of the wall', function()
        player:setPos(southWest.x, southWest.y, southWest.z)

        assert(mob:canSee(player), 'nothing stands between the mob and the player')
    end)

    it('does not see a player behind the ruin wall', function()
        player:setPos(eastOfWall.x, eastOfWall.y, eastOfWall.z)

        assert(not mob:canSee(player), 'the ruin wall should block the mob line of sight')
        assert(not player:canSee(mob), 'the ruin wall should block the player line of sight')
    end)
end)
