-----------------------------------
-- Meeble Burrows: every kind of goal, with one expedition for each
-----------------------------------
local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Meeble Burrows', function()
    after_each(scriptErrors.assertNoneInInstances)

    ---@type CClientEntityPair
    local leader
    ---@type CClientEntityPair
    local member
    local instance

    local function wait(seconds)
        local finish = xi.test.world:getSteadyTime() + seconds
        while xi.test.world:getSteadyTime() < finish do
            xi.test.world:skipTime(1)
        end
    end

    local function enter(course, expedition, zoneId)
        local players = {}
        for index = 1, 2 do
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.SAUROMUGUE_CHAMPAIGN, job = xi.job.WAR, level = 99 })
            player:addKeyItem(xi.keyItem.MOBLIN_PHEROMONE_SACK)
            player.entities:moveTo('Utrig')
            players[index] = player
        end

        leader, member = players[1], players[2]
        leader.actions:inviteToParty(member)
        member.actions:acceptPartyInvite()

        leader:setCharVar('MeebleExpedition', course * 10 + expedition)
        leader.entities:gotoAndTrigger('Utrig')
        leader.events:update(5502, bit.bor(1008 + course, bit.lshift(expedition, 16)))
        xi.test.world:tick(xi.tick.TIME)
        leader.events:finish(5502, 4)
        xi.test.world:tick()
        wait(4)

        for _, player in ipairs(players) do
            player.assert:inZone(zoneId)
            player:setUnkillable(true)
        end

        instance = assert(leader:getInstance())
    end

    local function find(name, index)
        return assert(Instance:findAll(instance, name)[index or 1], string.format('No %s', name))
    end

    local function getReached()
        return instance:getData().reached
    end

    local function assertReached(goal)
        assert(getReached() == goal, string.format('Goal %d, not %d', getReached(), goal))
    end

    local function kill(name, amount)
        for _, mob in ipairs(Instance:findAll(instance, name)) do
            if mob:isAlive() and amount > 0 then
                amount = amount - 1
                mob:setHP(0)
            end
        end

        wait(1)
        assert(amount == 0, string.format('%d %s too few', amount, name))
    end

    local function isAt(player, x, z)
        return math.abs(player:getXPos() - x) < 5 and math.abs(player:getZPos() - z) < 5
    end

    local function blow(player, whistle)
        local slot = assert(player:findItem(whistle, xi.inv.TEMP_ITEMS), 'No whistle'):getSlotID()
        player.actions:useItem(player, slot, xi.inv.TEMP_ITEMS)
        wait(15)
    end

    it('starts the expedition that was registered, in its own place', function()
        enter(2, 5, xi.zone.GHOYUS_REVERIE)
        assert(find('Silagilith'):isAlive(), 'Wrong mobs')
        assert(isAt(leader, 459, 364), 'Wrong place')
        assert(find('Speleological_Handbook'):checkDistance(leader) < 5, 'The handbook is somewhere else')

        leader.entities:gotoAndTrigger(find('Speleological_Handbook'))
        leader.events:expect({ eventId = 306 })
    end)

    it('opens nothing without a registration', function()
        leader = xi.test.world:spawnPlayer({ zone = xi.zone.SAUROMUGUE_CHAMPAIGN, job = xi.job.WAR, level = 99 })
        leader:addKeyItem(xi.keyItem.MOBLIN_PHEROMONE_SACK)
        leader.entities:gotoAndTrigger('Utrig')
        leader.events:expectNotInEvent()
    end)

    it('pays for the goals when someone ends it with the Terminus Whistle', function()
        enter(1, 1, xi.zone.GHOYUS_REVERIE)
        kill('Tumultuous_Worm', 9)
        assertReached(0)
        assert(not leader:hasItem(xi.item.TERMINUS_WHISTLE, xi.inv.TEMP_ITEMS), 'The whistle is there too early')
        kill('Crusted_Pincer', 1)
        assertReached(1)
        kill('Crusted_Pincer', 10)
        assertReached(2)
        assert(not instance:completed(), 'It ended by itself')

        blow(member, xi.item.TERMINUS_WHISTLE)
        for _, player in ipairs({ leader, member }) do
            assert(player:getCurrency('research_mark') == 1500, string.format('%d marks', player:getCurrency('research_mark')))
            player.events:finish(305, 0)
        end

        xi.test.world:tick()
        leader.assert:inZone(xi.zone.SAUROMUGUE_CHAMPAIGN)
        member.assert:inZone(xi.zone.SAUROMUGUE_CHAMPAIGN)
        assert(leader:getCharVar('MeebleExpedition') == 0, 'Still registered')
    end)

    it('pays the one who leaves with the Hiatus Whistle, and the others go on', function()
        enter(3, 4, xi.zone.GHOYUS_REVERIE)
        kill('Befouled_Slime', 5)
        assertReached(1)

        blow(member, xi.item.HIATUS_WHISTLE)
        member.events:finish(305, 0)
        xi.test.world:tick()
        member.assert:inZone(xi.zone.SAUROMUGUE_CHAMPAIGN)
        assert(member:getCurrency('research_mark') == 850, string.format('%d marks', member:getCurrency('research_mark')))

        leader.assert:inZone(xi.zone.GHOYUS_REVERIE)
        kill('Fetid_Slime', 5)
        assertReached(2)
    end)

    it('pays nothing when the time is up', function()
        enter(3, 4, xi.zone.GHOYUS_REVERIE)
        kill('Befouled_Slime', 5)
        instance:setTimeLeft(2)
        wait(5)
        assert(instance:failed(), 'Not over')
        leader.events:finish(302, 0)
        xi.test.world:tick()
        leader.assert:inZone(xi.zone.SAUROMUGUE_CHAMPAIGN)
        assert(leader:getCurrency('research_mark') == 0, 'It paid')
    end)

    it('has a boss that is the only goal, and pays even without a whistle', function()
        enter(1, 5, xi.zone.GHOYUS_REVERIE)
        kill('Goldwing', 1)
        assertReached(3)
        assert(leader:hasKeyItem(xi.keyItem.GOLDEN_WING), 'No key item')
        assert(instance:getTimeLeft() <= 300, 'The time was not cut')

        instance:setTimeLeft(3)
        wait(5)
        assert(instance:completed(), 'Lost')
        assert(leader:getCurrency('research_mark') == 1000, string.format('%d marks', leader:getCurrency('research_mark')))
    end)

    it('can want certain enemies first', function()
        enter(1, 2, xi.zone.GHOYUS_REVERIE)
        kill('Feeble_Eft', 8)
        assertReached(0)
        kill('Pugnacious_Eft', 1)
        assertReached(2)
        kill('Bellicose_Tarichuk', 1)
        assertReached(3)
    end)

    describe('without being found', function()
        local function examine(amount)
            for index = 1, 9 do
                local spot = Instance:findAll(instance, string.format('qm%d', index))[1]
                if
                    amount > 0 and
                    spot and
                    spot:getStatus() == xi.status.NORMAL and
                    spot:getLocalVar('isExamined') == 0
                then
                    amount = amount - 1
                    leader.entities:gotoAndTrigger(spot)
                end
            end

            assert(amount == 0, 'Not enough of them')
        end

        before_each(function()
            enter(1, 3, xi.zone.GHOYUS_REVERIE)

            -- Only the one the test wants may find them.
            for _, mob in pairs(instance:getMobs()) do
                mob:setMobMod(xi.mobMod.NO_AGGRO, 1)
            end
        end)

        it('has a third goal for four targets', function()
            examine(3)
            assertReached(2)
            examine(1)
            assertReached(3)
        end)

        it('loses it when an enemy finds someone', function()
            local mob = find('Peckish_Cockatrice')
            leader.entities:moveTo(mob)
            mob:updateEnmity(leader)
            wait(2)
            examine(4)
            assertReached(2)
        end)

        it('does not lose it when they attack first', function()
            local mob = find('Peckish_Cockatrice')
            leader.entities:moveTo(mob)
            mob:takeDamage(10, leader)
            mob:updateEnmity(leader)
            wait(4)
            assert(mob:isEngaged(), 'It does not fight back')
            examine(4)
            assertReached(3)
        end)
    end)

    it('calls more moblins when the first safepoint is out', function()
        enter(1, 4, xi.zone.GHOYUS_REVERIE)
        local before = #instance:getMobs()
        kill('Subterranean_Safepoint', 1)
        assertReached(1)
        wait(1)

        local up = 0
        for _, mob in ipairs(Instance:findAll(instance, 'Moblin_Militant')) do
            up = up + (mob:isAlive() and 1 or 0)
        end

        assert(before > 0 and up == 10, string.format('%d militants', up))
        kill('Subterranean_Safepoint', 2)
        assertReached(3)
    end)

    it('wants everyone at the end of the way', function()
        enter(3, 1, xi.zone.GHOYUS_REVERIE)
        leader.entities:gotoAndTrigger(find('Goal'))
        assertReached(1)
        leader.entities:gotoAndTrigger(find('Goal'))
        assertReached(1)
        wait(6 * 60)
        member.entities:gotoAndTrigger(find('Goal'))
        assertReached(2)
    end)

    it('loses the last goal for a meeble', function()
        enter(2, 3, xi.zone.GHOYUS_REVERIE)
        kill('Osteoguard', 15)
        assertReached(2)
        kill('Snarling_Meeble', 1)
        kill('Osteoguard', 13)
        assertReached(2)
    end)

    it('wants worms brought to Ollek', function()
        enter(2, 4, xi.zone.GHOYUS_REVERIE)
        leader.entities:gotoAndTrigger(find('qm4'))
        assert(leader:hasItem(xi.item.BURROW_WORM, xi.inv.TEMP_ITEMS), 'No worm')
        assert(find('qm4'):getStatus() == xi.status.DISAPPEAR, 'There is another one')

        leader.entities:gotoAndTrigger(find('Ollek'))
        for _ = 2, 5 do
            assertReached(0)
            leader:addTempItem(xi.item.BURROW_WORM)
            leader.entities:gotoAndTrigger(find('Ollek'))
        end

        assertReached(1)
    end)

    it('only counts two kinds in turn', function()
        enter(3, 2, xi.zone.GHOYUS_REVERIE)
        kill('Varaneft', 2)
        assert(instance:getData().count == 1, 'Both counted')
        for _ = 1, 3 do
            kill('Tectochuk', 1)
            kill('Varaneft', 1)
        end

        kill('Tectochuk', 1)
        assertReached(1)
    end)

    it('sends waves until the time they have to live through is over', function()
        enter(3, 3, xi.zone.GHOYUS_REVERIE)
        wait(20)
        assert(find('Lair_Lizard'):isEngaged(), 'They do not come')
        wait(285)
        assertReached(1)

        member:setUnkillable(false)
        member:setHP(0)
        wait(7 * 60)
        assertReached(2)
    end)

    it('wants everyone at each point', function()
        enter(4, 2, xi.zone.RUHOTZ_SILVERMINES)
        for _, mob in pairs(instance:getMobs()) do
            DespawnMob(mob:getID(), instance)
        end

        leader.entities:gotoAndTrigger(find('Point_1'))
        assertReached(1)
        leader.entities:gotoAndTrigger(find('Point_2'))
        assertReached(1)
        member.entities:gotoAndTrigger(find('Point_1'))

        for goal = 2, 3 do
            leader.entities:gotoAndTrigger(find(string.format('Point_%d', goal)))
            assertReached(goal - 1)
            member.entities:gotoAndTrigger(find(string.format('Point_%d', goal)))
            assertReached(goal)
        end
    end)

    it('counts pairs that fall together', function()
        enter(5, 2, xi.zone.EVERBLOOM_HOLLOW)
        kill('Hirudinid', 1)
        wait(5)
        kill('Stagdella', 1)
        wait(5)
        assert(instance:getData().count == 0, 'They were not together')

        for _ = 1, 4 do
            find('Hirudinid')
            kill('Hirudinid', 1)
            kill('Stagdella', 1)
            wait(4)
        end

        assertReached(1)
    end)

    it('has every other expedition as well', function()
        for _, expedition in ipairs({ { 2, 1, 'Fiendish_Weapon' }, { 2, 2, 'Tenebrous_Bat' }, { 3, 5, 'Surtr' } }) do
            enter(expedition[1], expedition[2], xi.zone.GHOYUS_REVERIE)
            assert(find(expedition[3]):isAlive(), string.format('No %s', expedition[3]))
            wait(60)
        end

        enter(4, 1, xi.zone.RUHOTZ_SILVERMINES)
        assert(find('Ignoble_Ghoisdos'):isAlive(), 'No Ignoble_Ghoisdos')

        enter(5, 1, xi.zone.EVERBLOOM_HOLLOW)
        assert(find('Tunnel_Crab'):isAlive(), 'No Tunnel_Crab')
        assert(not find('Cave_Kraken'):isAlive(), 'The kraken is up before anyone fished')
    end)
end)
