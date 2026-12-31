-- Pins the jobs, stats and modifiers a trust gets from its species and trust data.

describe('Trust attributes', function()
    ---@type CClientEntityPair
    local player

    local function summon(spell)
        player:spawnTrust(spell)
        xi.test.world:skipTime(1)

        for _, member in ipairs(player:getPartyWithTrusts()) do
            if member:isTrust() then
                return member
            end
        end

        return nil
    end

    local function assertTrust(trust, expected)
        assert(trust, 'trust was not summoned')
        assert(trust:getMainJob() == expected.mainJob, string.format('main job %d', trust:getMainJob()))
        assert(trust:getSubJob() == expected.subJob, string.format('sub job %d', trust:getSubJob()))
        assert(trust:getMaxHP() == expected.hp, string.format('max HP %d', trust:getMaxHP()))
        assert(trust:getMaxMP() == expected.mp, string.format('max MP %d', trust:getMaxMP()))

        for mod, value in pairs(expected.stats) do
            local actual = trust:getStat(mod)
            assert(actual == value, string.format('stat %d: expected %d, got %d', mod, value, actual))
        end

        for name, mod in pairs(xi.mod) do
            local actual = trust:getMod(mod)
            local value  = expected.mods[mod] or 0
            assert(actual == value, string.format('mod %s: expected %d, got %d', name, value, actual))
        end
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 75 })
    end)

    it('builds a melee trust', function()
        assertTrust(summon(xi.magic.spell.NAJI),
        {
            mainJob = xi.job.WAR,
            subJob  = xi.job.NONE,
            hp      = 1274,
            mp      = 0,
            stats   =
            {
                [xi.mod.STR] = 75,
                [xi.mod.DEX] = 66,
                [xi.mod.VIT] = 61,
                [xi.mod.AGI] = 66,
                [xi.mod.INT] = 53,
                [xi.mod.MND] = 53,
                [xi.mod.CHR] = 58,
                [xi.mod.ATT] = 292,
                [xi.mod.DEF] = 346,
                [xi.mod.ACC] = 258,
                [xi.mod.EVA] = 258,
            },
            mods    =
            {
                [xi.mod.FENCER_TP_BONUS]    = 400,
                [xi.mod.FENCER_CRITHITRATE] = 7,
                [xi.mod.SMITE]              = 38,
                [xi.mod.VIRUSRES]           = 25,
                [xi.mod.DOUBLE_ATTACK]      = 14,
                [xi.mod.DAMAGE_LIMIT]       = 10,
                [xi.mod.BASE_HP]            = 120,
                [xi.mod.ATT]                = 247,
                [xi.mod.RATT]               = 247,
                [xi.mod.ACC]                = 225,
                [xi.mod.RACC]               = 225,
                [xi.mod.EVA]                = 225,
                [xi.mod.MEVA]               = 171,
                [xi.mod.DEF]                = 247,
            },
        })
    end)

    it('builds a caster trust', function()
        assertTrust(summon(xi.magic.spell.SHANTOTTO),
        {
            mainJob = xi.job.BLM,
            subJob  = xi.job.NONE,
            hp      = 867,
            mp      = 616,
            stats   =
            {
                [xi.mod.STR] = 53,
                [xi.mod.DEX] = 66,
                [xi.mod.VIT] = 53,
                [xi.mod.AGI] = 66,
                [xi.mod.INT] = 75,
                [xi.mod.MND] = 58,
                [xi.mod.CHR] = 61,
                [xi.mod.ATT] = 259,
                [xi.mod.DEF] = 312,
                [xi.mod.ACC] = 258,
                [xi.mod.EVA] = 258,
            },
            mods    =
            {
                [xi.mod.HASTE_MAGIC]                = 1000,
                [xi.mod.ELEMENTAL_CELERITY]         = 20,
                [xi.mod.CONSERVE_MP]                = 25,
                [xi.mod.MAGIC_BURST_BONUS_UNCAPPED] = 9,
                [xi.mod.CLEAR_MIND]                 = 2,
                [xi.mod.ATT]                        = 225,
                [xi.mod.RATT]                       = 225,
                [xi.mod.ACC]                        = 225,
                [xi.mod.RACC]                       = 225,
                [xi.mod.EVA]                        = 225,
                [xi.mod.MEVA]                       = 171,
                [xi.mod.MATT]                       = 40,
                [xi.mod.MACC]                       = 8,
                [xi.mod.MPHEAL]                     = 15,
                [xi.mod.DEF]                        = 225,
            },
        })
    end)
end)
