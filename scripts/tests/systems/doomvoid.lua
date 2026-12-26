-----------------------------------
-- The Sandworm's Doomvoid and the arenas it leads to. Events, spots and exits are from retail captures.
-----------------------------------
local everbloom = { zone = xi.zone.EVERBLOOM_HOLLOW,   nm = 'King_Arthro', x = 382.653,  exit = xi.zone.EAST_RONFAURE_S     }
local ruhotz    = { zone = xi.zone.RUHOTZ_SILVERMINES, nm = 'Guivre',      x = 219.627,  exit = xi.zone.NORTH_GUSTABERG_S   }
local ghoyu     = { zone = xi.zone.GHOYUS_REVERIE,     nm = 'Serket',      x = -457.998, exit = xi.zone.WEST_SARUTABARUTA_S }

local fronts =
{
    { name = 'East Ronfaure',         zone = xi.zone.EAST_RONFAURE_S,         event = 264, arena = everbloom },
    { name = 'Batallia Downs',        zone = xi.zone.BATALLIA_DOWNS_S,        event = 203, arena = everbloom },
    { name = 'North Gustaberg',       zone = xi.zone.NORTH_GUSTABERG_S,       event = 202, arena = ruhotz    },
    { name = 'Rolanberry Fields',     zone = xi.zone.ROLANBERRY_FIELDS_S,     event = 264, arena = ruhotz    },
    { name = 'West Sarutabaruta',     zone = xi.zone.WEST_SARUTABARUTA_S,     event = 264, arena = ghoyu     },
    { name = 'Meriphataud Mountains', zone = xi.zone.MERIPHATAUD_MOUNTAINS_S, event = 264, arena = ghoyu     },
    { name = 'Sauromugue Champaign',  zone = xi.zone.SAUROMUGUE_CHAMPAIGN_S,  event = 264, arena = ghoyu     },
}

local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Doomvoid', function()
    after_each(scriptErrors.assertNoneInInstances)

    -- Only what is rolled out of a hundred. Everything else in the world still needs a valid pick.
    local function rollChance(result)
        local randomInt = math.randomInt
        stub('math.randomInt', function(low, high)
            if low == 1 and high == 100 then
                return result
            end

            return randomInt(low, high)
        end)
    end

    local function engageSandworm(player)
        local sandworm = player.entities:moveTo('Sandworm')
        sandworm:spawn()
        sandworm:setUnkillable(true)
        sandworm:setMobMod(xi.mobMod.NO_MOVE, 1)
        sandworm:setAutoAttackEnabled(false)
        sandworm:setHP(sandworm:getMaxHP() * 0.2)
        sandworm:updateClaim(player)
        xi.test.world:tick()

        return sandworm
    end

    local function useDoomvoid(sandworm, player)
        sandworm:useMobAbility(xi.mobSkill.DOOMVOID, player)
        for _ = 1, 4 do
            xi.test.world:skipTime(1)
        end

        xi.test.world:tick(xi.tick.TIME)
    end

    local function enterArena(front)
        local player   = xi.test.world:spawnPlayer({ zone = front.zone, level = 75 })
        local sandworm = engageSandworm(player)
        useDoomvoid(sandworm, player)
        player.events:expect({ eventId = front.event })
        xi.test.world:tick()
        player.assert:inZone(front.arena.zone)

        return player, assert(player:getInstance()), sandworm
    end

    for _, front in ipairs(fronts) do
        it(string.format('swallows a player in %s', front.name), function()
            rollChance(100)
            local player, instance, sandworm = enterArena(front)

            assert(math.abs(player:getXPos() - front.arena.x) < 0.01, string.format('Landed at %f', player:getXPos()))
            assert(Instance:isAnyAlive(instance, { front.arena.nm }), 'The NM is missing')
            assert(not Instance:isAnyAlive(instance, { 'Lambton_Worm' }), 'Both NMs are up')

            assert(not sandworm:isSpawned(), 'The Sandworm stayed')
            assert(not player:hasTitle(xi.title.SANDWORM_WRANGLER), 'Got the title without beating it')

            instance:fail()
            player.events:expect({ eventId = 10000 })
            xi.test.world:tick()
            player.assert:inZone(front.arena.exit)
        end)
    end

    it('sometimes has the Lambton Worm', function()
        rollChance(1)
        local _, instance = enterArena(fronts[1])

        assert(Instance:isAnyAlive(instance, { 'Lambton_Worm' }), 'The Lambton Worm is missing')
        assert(not Instance:isAnyAlive(instance, { 'King_Arthro' }), 'Both NMs are up')
    end)

    it('goes on after the NM falls, until the hour is over', function()
        rollChance(100)
        local player, instance = enterArena(fronts[1])

        player:claimAndKillMob(assert(GetMobByID(zones[xi.zone.EVERBLOOM_HOLLOW].mob.DOOMVOID_NM, instance)))
        xi.test.world:skipTime(5)
        assert(not instance:completed() and not instance:failed(), 'The run ended with the NM')

        xi.test.world:skipTime(60 * 60)
        xi.test.world:skipTime(1)
        assert(instance:failed(), 'Still running after an hour')
    end)

    it('takes the party members in range into one run, and nobody else', function()
        local front  = fronts[1]
        local leader = xi.test.world:spawnPlayer({ zone = front.zone, level = 75 })
        local member = xi.test.world:spawnPlayer({ zone = front.zone, level = 75 })
        local far    = xi.test.world:spawnPlayer({ zone = front.zone, level = 75 })
        local other  = xi.test.world:spawnPlayer({ zone = front.zone, level = 75 })
        for _, invited in ipairs({ member, far }) do
            leader.actions:inviteToParty(invited)
            invited.actions:acceptPartyInvite()
        end

        local sandworm = engageSandworm(leader)
        member.entities:moveTo('Sandworm')
        other.entities:moveTo('Sandworm')
        far:setPos(sandworm:getXPos() + 60, sandworm:getYPos(), sandworm:getZPos())
        useDoomvoid(sandworm, leader)

        leader.events:expect({ eventId = front.event })
        member.events:expect({ eventId = front.event })
        far.events:expectNotInEvent()
        other.events:expectNotInEvent()
        xi.test.world:tick()

        leader.assert:inZone(front.arena.zone)
        member.assert:inZone(front.arena.zone)
        assert(#leader:getInstance():getChars() == 2, 'The party is not in one run')
        far.assert:inZone(front.zone)
        other.assert:inZone(front.zone)
    end)

    it('is only used at low HP, and once', function()
        local player   = xi.test.world:spawnPlayer({ zone = fronts[1].zone, level = 75 })
        local sandworm = engageSandworm(player)
        assert(xi.sandworm.canSwallow(sandworm), 'Refused at 20%')

        sandworm:setHP(sandworm:getMaxHP() * 0.3)
        assert(not xi.sandworm.canSwallow(sandworm), 'Allowed at 30%')

        sandworm:setHP(sandworm:getMaxHP() * 0.2)
        useDoomvoid(sandworm, player)
        assert(not xi.sandworm.canSwallow(sandworm), 'Allowed twice')
    end)
end)
