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

    it('is something the Sandworm does by itself', function()
        local player   = xi.test.world:spawnPlayer({ zone = fronts[1].zone, level = 75 })
        local sandworm = engageSandworm(player)
        player:setUnkillable(true)

        for _ = 1, 120 do
            if sandworm:getData().swallowed then
                break
            end

            sandworm:setTP(3000)
            xi.test.world:skipTime(1)
        end

        assert(sandworm:getData().swallowed, 'It never did')

        -- The arena takes a tick, and so does the Sandworm to leave. Neither may happen in the next test.
        xi.test.world:skipTime(2)
        xi.test.world:tick(xi.tick.TIME)
    end)

    describe('King Arthro', function()
        local player
        local king

        before_each(function()
            rollChance(100)

            local instance
            player, instance = enterArena(fronts[1])
            king = assert(GetMobByID(zones[xi.zone.EVERBLOOM_HOLLOW].mob.DOOMVOID_NM, instance))
            player:setUnkillable(true)
            player.entities:moveTo(king)
            king:updateEnmity(player)
            xi.test.world:skipTime(2)
        end)

        local function getCrabs()
            local crabs = {}
            for _, mob in pairs(player:getInstance():getMobs()) do
                if mob:getName() == 'Knight_Crab' and mob:isAlive() then
                    table.insert(crabs, mob)
                end
            end

            return crabs
        end

        local function useBubbleShower()
            king:useMobAbility(xi.mobSkill.BUBBLE_SHOWER_1)
            for _ = 1, 10 do
                xi.test.world:skipTime(1)
            end
        end

        it('takes 1 damage from anything but critical hits and bursts', function()
            assert(math.abs(king:getMaxHP() - 32000) < 500, string.format('%d HP', king:getMaxHP()))
            assert(king:physicalDmgTaken(1000, xi.damageType.SLASHING) == 1 and king:checkDamageCap(1000) == 1, 'A plain hit did more')
            assert(king:physicalDmgTaken(1000, xi.damageType.SLASHING, true) > 1 and king:checkDamageCap(1000, true) == 1000, 'A critical hit did not')
            assert(xi.additionalEffect.calcDamage(player, xi.element.FIRE, king, 1000) == 1, 'An additional effect did more')

            king:setMobAbilityEnabled(false)
            king:setMagicCastingEnabled(false)
            player:setMod(xi.mod.ACC, 5000)
            player:setMod(xi.mod.ATT, 5000)

            player:changeJob(xi.job.PLD)
            player:setLevel(99)
            player:setSkillLevel(xi.skill.SWORD, 4000)
            player:addItem(xi.item.BURTGANG_99)
            player:equipItem(xi.item.BURTGANG_99, nil, xi.slot.MAIN)

            local plain      = {}
            local critical   = {}
            local isCritical = false
            king:addListener('CRITICAL_TAKE', 'TEST_CRITICAL', function()
                isCritical = true
            end)

            king:addListener('TAKE_DAMAGE', 'TEST_TAKEN', function(mob, amount)
                table.insert(isCritical and critical or plain, amount)
                isCritical = false
            end)

            player.actions:engage(king)
            for _, critRate in ipairs({ 0, 100 }) do
                player:setMod(xi.mod.CRITHITRATE, critRate)
                for _ = 1, 15 do
                    xi.test.world:skipTime(1)
                end
            end

            assert(#plain > 0 and math.max(unpack(plain)) == 1, string.format('Plain hits for %s', table.concat(plain, ' ')))
            assert(#critical > 0 and math.min(unpack(critical)) > 1, string.format('Critical hits for %s', table.concat(critical, ' ')))

            -- Only automatic attacks have the event.
            plain = {}
            player:setTP(3000)
            player.actions:useWeaponskill(king, xi.weaponskill.VORPAL_BLADE)
            xi.test.world:skipTime(3)
            assert(math.max(0, unpack(plain)) > 50, string.format('A critical weapon skill for %s', table.concat(plain, ' ')))
        end)

        it('calls a crab with each Bubble Shower, up to twelve, and they fall with him', function()
            king:setMobAbilityEnabled(false)
            king:setMagicCastingEnabled(false)

            for used = 1, 13 do
                useBubbleShower()
                assert(#getCrabs() == math.min(used, 12), string.format('%d crabs after %d', #getCrabs(), used))
            end

            local level = getCrabs()[1]:getMainLvl()
            assert(level >= 70 and level <= 72, string.format('Level %d', level))

            player:claimAndKillMob(king)
            xi.test.world:skipTime(2)
            assert(#getCrabs() == 0, string.format('%d crabs are left', #getCrabs()))
        end)

        it('is healed by the crabs', function()
            king:setMobAbilityEnabled(false)
            king:setMagicCastingEnabled(false)
            king:setHP(king:getMaxHP() / 2)
            useBubbleShower()

            local hp = king:getHP()
            for _ = 1, 90 do
                xi.test.world:skipTime(1)
            end

            assert(king:getHP() > hp + 300, string.format('From %d to %d', hp, king:getHP()))
        end)
    end)
end)
