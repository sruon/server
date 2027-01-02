describe('20 in Pirate Years', function()
    describe('Tsuchigumo', function()
        ---@type CClientEntityPair
        local player
        ---@type CTestEntity
        local mob

        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.EASTERN_ALTEPA_DESERT, job = xi.job.WAR, level = 42 })
            mob    = player.entities:moveTo('Tsuchigumo')
            if not mob:isSpawned() then
                mob:spawn()
            end

            stub('applyResistanceAddEffect', 1)
        end)

        it('poisons on a roll of 30', function()
            stub('math.randomInt', 30)
            xi.zones.Eastern_Altepa_Desert.mobs.Tsuchigumo.onAdditionalEffect(mob, player, 10)
            player.assert:hasEffect(xi.effect.POISON)
        end)

        it('poisons for 25 HP per tick', function()
            stub('math.randomInt', 1)
            xi.zones.Eastern_Altepa_Desert.mobs.Tsuchigumo.onAdditionalEffect(mob, player, 10)
            local poison = player:getStatusEffect(xi.effect.POISON)
            assert(poison, 'Player is not poisoned')
            assert(poison:getPower() == 25, string.format('Poison power %d', poison:getPower()))
        end)
    end)
end)
