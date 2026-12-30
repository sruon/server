local ID = zones[xi.zone.HAZHALM_TESTING_GROUNDS]

describe('Einherjar special mobs', function()
    ---@type table
    local chamberData

    ---@type CBaseEntity
    local leech

    ---@type CBaseEntity
    local boss

    ---@param ids table
    local function getSpecial(ids)
        local special = GetMobByID(ids[xi.einherjar.chamber.HELMWIGE])
        assert(special, 'precondition: the special mob should exist')
        special:setLocalVar('[ein]chamber', chamberData.id)

        return special
    end

    ---@param roll integer
    local function killMuninn(roll)
        stub('math.randomInt', roll)
        xi.einherjar.onSpecialMobDeath(getSpecial(ID.mob.MUNINN))
    end

    before_each(function()
        local leechId  = ID.mob.UTGARTH_LEECH[1]
        local leechMob = GetMobByID(leechId)
        local bossMob  = GetMobByID(ID.mob.ARIRI_SAMARIRI)
        assert(leechMob and bossMob, 'precondition: the mobs should exist')
        leech = leechMob
        boss  = bossMob
        DespawnMob(leech:getID())
        DespawnMob(boss:getID())
        xi.test.world:tick()

        local player = xi.test.world:spawnPlayer({ zone = xi.zone.HAZHALM_TESTING_GROUNDS, level = 75 })
        stub('xi.einherjar.makeChamberPlan', { boss = boss:getID(), waves = { { leechId } }, waveCount = 1 })
        local newChamber = xi.einherjar.createNewChamber(xi.einherjar.chamber.HELMWIGE, player)
        assert(newChamber, 'precondition: the chamber should open')
        chamberData = newChamber
        xi.einherjar.onChamberEnter(chamberData, player)
        assert(leech:isSpawned() and boss:isSpawned(), 'precondition: the wave and the boss should be up')
    end)

    describe('Muninn', function()
        it('can take HP from regular mobs, but not from the boss', function()
            killMuninn(1)

            local expected = leech:getMaxHP() - math.floor(leech:getMaxHP() * 10 / 100)
            assert(leech:getHP() == expected, string.format('expected %d HP, got %d', expected, leech:getHP()))
            assert(boss:getHP() == boss:getMaxHP(), 'the boss should not lose HP')
        end)

        it('can slow regular mobs, but not the boss', function()
            killMuninn(36)

            local expected = math.floor(leech:getBaseDelay() * 1000 / 60 * 25 / 100)
            assert(leech:getMod(xi.mod.DELAY) == expected, string.format('expected %d, got %d', expected, leech:getMod(xi.mod.DELAY)))
            assert(leech:getHP() == leech:getMaxHP(), 'only one effect should apply')
            assert(boss:getMod(xi.mod.DELAY) == 0, 'the boss should not be slowed')
        end)

        it('can raise the magic damage regular mobs take, but not the boss', function()
            local before = boss:getMod(xi.mod.UDMGMAGIC)
            killMuninn(100)

            assert(leech:getMod(xi.mod.UDMGMAGIC) == 2000, string.format('got %d', leech:getMod(xi.mod.UDMGMAGIC)))
            assert(boss:getMod(xi.mod.UDMGMAGIC) == before, 'the boss should not change')
        end)
    end)

    it('Saehrimnir can speed up regular mobs by despawning, but not the boss', function()
        stub('math.randomInt', 1)
        xi.einherjar.onSpecialMobDespawn(getSpecial(ID.mob.SAEHRIMNIR))

        assert(leech:getMod(xi.mod.DELAY) < 0, 'the leech should attack faster')
        assert(boss:getMod(xi.mod.DELAY) == 0, 'the boss should not attack faster')
    end)
end)
