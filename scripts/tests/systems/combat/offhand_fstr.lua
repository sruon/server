-- An off-hand swing caps fSTR with the off-hand weapon's rank.
--
-- Original bug: the melee fSTR function ignored the slot and always read the main weapon's rank.

describe('Off-hand fSTR', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local mob

    local setUnkillable = xi.test.helpers.useUnkillableMob(function(target)
        target:despawn()
    end)

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.NIN, level = 99 })
        player:setUnkillable(true)

        -- Rank 5 in the main hand caps fSTR at 13, rank 0 in the off hand caps it at 8.
        player:addItem(xi.item.STRATEGEMA_KNIFE)
        player:equipItem(xi.item.STRATEGEMA_KNIFE, nil, xi.slot.MAIN)
        player:addItem(xi.item.DAGGER)
        player:equipItem(xi.item.DAGGER, nil, xi.slot.SUB)

        -- STR - VIT past the upper cap for both weapons.
        player:setMod(xi.mod.STR, 300)

        mob = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        setUnkillable(mob)
        mob:setMobAbilityEnabled(false)
    end)

    it('uses the off-hand weapon rank', function()
        assert(player:getWeaponDmgRank() == 5, string.format('setup: expected main weapon rank 5, got %d', player:getWeaponDmgRank()))
        assert(player:getOffhandDmgRank() == 0, string.format('setup: expected off-hand weapon rank 0, got %d', player:getOffhandDmgRank()))

        local mainFSTR = xi.combat.physical.calculateMeleeStatFactor(player, mob, xi.slot.MAIN)
        local subFSTR  = xi.combat.physical.calculateMeleeStatFactor(player, mob, xi.slot.SUB)

        assert(mainFSTR == 13, string.format('expected main hand fSTR 13, got %s', tostring(mainFSTR)))
        assert(subFSTR == 8, string.format('expected off-hand fSTR 8, got %s', tostring(subFSTR)))
    end)

    it('passes the off-hand slot from auto-attacks', function()
        assert(player:isDualWielding(), 'setup: expected the player to dual wield')

        player:setMod(xi.mod.ACC, 1000)
        local fSTR = spy('xi.combat.physical.calculateMeleeStatFactor')

        player:setPos(mob:getXPos() + 1, mob:getYPos(), mob:getZPos())
        player:lookAt(mob:getPos())
        player.actions:engage(mob)

        local offhandCalls = 0
        for _ = 1, 30 do
            player:setPos(mob:getXPos() + 1, mob:getYPos(), mob:getZPos())
            player:lookAt(mob:getPos())
            xi.test.world:skipTime(1)

            offhandCalls = 0
            for _, call in ipairs(fSTR.calls) do
                if call.returned == 8 then
                    offhandCalls = offhandCalls + 1
                end
            end

            if offhandCalls > 0 then
                break
            end
        end

        assert(#fSTR.calls > 0, 'the player never landed a hit')
        assert(offhandCalls > 0, string.format('expected an off-hand fSTR of 8 in %d calls, got none', #fSTR.calls))
    end)
end)
