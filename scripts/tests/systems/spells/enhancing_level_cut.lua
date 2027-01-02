describe('Enhancing magic level cut', function()
    ---@type CClientEntityPair
    local caster
    ---@type CClientEntityPair
    local target

    before_each(function()
        caster = xi.test.world:spawnPlayer({ job = xi.job.WHM, level = 99 })
        target = xi.test.world:spawnPlayer({ job = xi.job.WAR, level = 99 })
        caster:addSpell(xi.magic.spell.INVISIBLE)
        caster:addSpell(xi.magic.spell.SHELL)
        target.actions:inviteToParty(caster)
        caster.actions:acceptPartyInvite()
    end)

    local function cast(spellId)
        caster.actions:useSpell(target, spellId)
        xi.test.world:tickEntity(caster) -- Start casting
        xi.test.world:skipTime(10)       -- Wait for completion
    end

    it('shortens Invisible below its learning level of 25', function()
        target:setLevel(24)

        -- No random bonus, so the base is 450s
        stub('math.randomInt', 0)

        cast(xi.magic.spell.INVISIBLE)

        local invisible = target:getStatusEffect(xi.effect.INVISIBLE)
        assert(invisible, 'Invisible was not applied')

        -- 450s * 24 / 25
        assert(invisible:getDuration() == 432000, string.format('Expected 432000ms, got %d', invisible:getDuration()))
    end)

    it('gives full Shell at its learning level of 17', function()
        target:setLevel(17)

        cast(xi.magic.spell.SHELL)

        local shell = target:getStatusEffect(xi.effect.SHELL)
        assert(shell, 'Shell was not applied')
        assert(shell:getDuration() == 1800000, string.format('Expected 1800000ms, got %d', shell:getDuration()))
    end)
end)
