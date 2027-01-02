describe('Feral Howl', function()
    ---@type CClientEntityPair
    local player

    ---@type CTestEntity
    local mob

    local keepAlive = xi.test.helpers.useUnkillableMob()

    local function useFeralHowl()
        player.packets:clear()
        player.actions:useAbility(mob, xi.jobAbility.FERAL_HOWL)
        xi.test.world:tickEntity(player)

        for _, action in ipairs(player.packets:actionPackets()) do
            if
                action.cmd_no == xi.action.category.JOBABILITY_FINISH and
                action.cmd_arg == xi.jobAbility.FERAL_HOWL
            then
                return action.target[1].result[1].message
            end
        end

        assert(false, 'Feral Howl sent no action packet')
    end

    before_each(function()
        player = xi.test.world:spawnPlayer(
        {
            zone  = xi.zone.WEST_RONFAURE,
            job   = xi.job.BST,
            level = 75,
        })

        -- Grants the ability without raising the merit, which needs the Mog House merit menu
        player:addLearnedAbility(xi.jobAbility.FERAL_HOWL)

        mob = player.entities:get('Wild_Rabbit')
        mob:respawn()
        keepAlive(mob)
        player.entities:moveTo(mob)

        stub('xi.data.statusEffect.isTargetResistant', false)
    end)

    it('terrorizes the target when the resist roll passes', function()
        stub('xi.data.statusEffect.isResistRateSuccessfull', true)

        assert(useFeralHowl() == xi.msg.basic.USES_JA, 'Feral Howl did not report a hit')
        mob.assert:hasEffect(xi.effect.TERROR)
    end)

    it('reports a miss when the resist roll fails', function()
        stub('xi.data.statusEffect.isResistRateSuccessfull', false)

        assert(useFeralHowl() == xi.msg.basic.JA_MISS_2, 'Feral Howl did not report a miss')
        mob.assert.no:hasEffect(xi.effect.TERROR)
    end)
end)
