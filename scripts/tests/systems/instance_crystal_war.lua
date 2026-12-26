-----------------------------------
-- The battles of Wings of the Goddess: from the entrance to the next step of their mission or quest.
-----------------------------------
local scriptErrors = require('scripts.tests.helpers.script_errors')

local wotg       = xi.mission.log_id.WOTG
local crystalWar = xi.questLog.CRYSTAL_WAR
local ghoyu      = xi.zone.GHOYUS_REVERIE
local everbloom  = xi.zone.EVERBLOOM_HOLLOW
local ruhotz     = xi.zone.RUHOTZ_SILVERMINES

describe('Wings of the Goddess battles', function()
    ---@type CClientEntityPair
    local player

    after_each(scriptErrors.assertNoneInInstances)

    local function wait(seconds)
        local finish = xi.test.world:getSteadyTime() + seconds
        while xi.test.world:getSteadyTime() < finish do
            xi.test.world:skipTime(1)
        end
    end

    local function find(instance, name)
        for _, entities in ipairs({ instance:getMobs(), instance:getNpcs() }) do
            for _, entity in pairs(entities) do
                if entity:getName() == name then
                    return entity
                end
            end
        end

        error(string.format('No %s', name))
    end

    local function countUp(instance, name)
        local count = 0
        for _, mob in pairs(instance:getMobs()) do
            if mob:getName() == name and mob:isAlive() then
                count = count + 1
            end
        end

        return count
    end

    local function fell(instance, name)
        for _, mob in pairs(instance:getMobs()) do
            if mob:getName() == name and mob:isAlive() then
                mob:setHP(0)
            end
        end

        wait(2)
    end

    local battles =
    {
        ['Into the Beast\'s Maw'] =
        {
            from = xi.zone.CASTLE_ZVAHL_BAILEYS_S, npc = 'Peculiar_Glint', event = 6, zone = ghoyu, keyItem = xi.keyItem.DISTRESS_SIGNAL_FLARE,
            mission = xi.mission.id.wotg.INTO_THE_BEASTS_MAW, var = 'Status', before = 4, after = 5, foes = { 'Count_Bifrons' },
        },
        ['Blood of Heroes'] =
        {
            from = xi.zone.XARCABARD_S, npc = 'Forbidding_Portal', event = 12, zone = ghoyu, keyItem = xi.keyItem.VIAL_OF_MILITARY_PRISM_POWDER,
            quest = xi.quest.id.crystalWar.BLOOD_OF_HEROES, before = 3, after = 4, foes = { 'Kingslayer_Doggvdegg' },
        },
        ['In a Haze of Glory'] =
        {
            from = xi.zone.GARLAIGE_CITADEL_S, npc = 'Wooden_Crates', event = 40, zone = ghoyu, keyItem = xi.keyItem.NUMBER_EIGHT_SHELTER_KEY,
            quest = xi.quest.id.crystalWar.IN_A_HAZE_OF_GLORY, before = 1, after = 2, foes = { 'Orcish_Turret' },
        },
        ['A Feast for Gnats'] =
        {
            from = xi.zone.SAUROMUGUE_CHAMPAIGN_S, npc = 'Abandoned_Mineshaft', event = 202, zone = ghoyu, keyItem = xi.keyItem.SIGNAL_FIRECRACKER,
            foes = { 'Confederate_Belfry' },
        },
        ['A Nation on the Brink'] =
        {
            from = xi.zone.BATALLIA_DOWNS_S, npc = 'Underpass_Hatch', event = 204, zone = everbloom, keyItem = xi.keyItem.UNDERPASS_HATCH_KEY,
            mission = xi.mission.id.wotg.A_NATION_ON_THE_BRINK, before = 1, after = 2,
            foes = { 'Orcish_Gladiator', 'Orcish_Hexspinner', 'Nickel_Quadav', 'Ruby_Quadav', 'Yagudo_Missionary', 'Yagudo_Abbot', 'One-eyed_Gwajboj' },
        },
        ['Bonds That Never Die'] =
        {
            from = xi.zone.JUGNER_FOREST_S, npc = 'Mossy_Stump', event = 4, zone = everbloom, keyItem = xi.keyItem.LENGTH_OF_JUGNER_IVY,
            quest = xi.quest.id.crystalWar.BONDS_THAT_NEVER_DIE, before = 3, after = 4, foes = { 'Young_Behemoth' },
        },
        ['Face of the Future'] =
        {
            from = xi.zone.YUGHOTT_GROTTO, npc = 'Scrape_Mark', event = 103, zone = everbloom, keyItem = xi.keyItem.ORCISH_INFILTRATION_KIT,
            quest = xi.quest.id.crystalWar.FACE_OF_THE_FUTURE, before = 4, after = 5, foes = { 'Fangmonger_Colossus' },
        },
        ['Honor Under Fire'] =
        {
            from = xi.zone.VUNKERL_INLET_S, npc = 'Beastman_Ensign', event = 200, zone = everbloom, keyItem = xi.keyItem.FLARE_GRENADE,
            quest = xi.quest.id.crystalWar.HONOR_UNDER_FIRE, before = 4, after = 5, foes = { 'Arch_Ahriman' },
        },
        ['Distorter of Time'] =
        {
            from = xi.zone.BEAUCEDINE_GLACIER_S, npc = 'Regal_Pawprints_9', event = 24, zone = ruhotz, keyItem = xi.keyItem.UMBRA_BUG,
            mission = xi.mission.id.wotg.DISTORTER_OF_TIME, var = 'Status', before = 0, after = 1, foes = { 'Cait_Sith_Ceithir' },
        },
        ['A Manifest Problem'] =
        {
            from = xi.zone.FORT_KARUGO_NARUGO_S, npc = 'Colorful_Door', event = 235, zone = ghoyu, keyItem = xi.keyItem.FORT_KEY,
        },
        ['Dungeons and Dancers'] =
        {
            from = xi.zone.BEAUCEDINE_GLACIER_S, npc = 'Regal_Pawprints_8', event = 23, zone = everbloom, keyItem = xi.keyItem.AROMA_BUG,
            mission = xi.mission.id.wotg.DUNGEONS_AND_DANCERS, var = 'Status', before = 1, after = 2,
        },
        ['Fire in the Hole'] =
        {
            from = xi.zone.NORTH_GUSTABERG_S, npc = 'Stonehoused_Adit', event = 203, zone = ruhotz, keyItem = xi.keyItem.SILVERMINE_KEY,
            quest = xi.quest.id.crystalWar.FIRE_IN_THE_HOLE, before = 1, after = 3,
        },
        ['Sins of the Mothers'] =
        {
            from = xi.zone.FORT_KARUGO_NARUGO_S, npc = 'Sunken_Hollow', event = 236, zone = ghoyu, keyItem = xi.keyItem.SUCCULENT_DRAGON_FRUIT,
        },
        ['Prelude to a Storm'] =
        {
            from = xi.zone.XARCABARD_S, npc = 'Spell-worked_Snow', event = 27, zone = ghoyu, keyItem = xi.keyItem.MAGELIGHT_SIGNAL_FLARE,
            mission = xi.mission.id.wotg.PRELUDE_TO_A_STORM, var = 'Status', before = 1, after = 2,
        },
        ['Storm\'s Crescendo'] =
        {
            from = xi.zone.XARCABARD_S, npc = 'Excavated_Snow', event = 28, zone = ghoyu, keyItem = xi.keyItem.ALCHEMICAL_SIGNAL_FLARE,
            mission = xi.mission.id.wotg.STORMS_CRESCENDO, var = 'Status', before = 1, after = 2,
        },
    }

    local function getProgress(battle)
        if battle.quest then
            return xi.quest.getVar(player, crystalWar, battle.quest, 'Prog')
        elseif battle.var then
            return xi.mission.getVar(player, wotg, battle.mission, battle.var)
        end

        return player:getMissionStatus(wotg)
    end

    local function enter(name)
        local battle = battles[name]
        player = xi.test.world:spawnPlayer({ zone = battle.from, job = xi.job.WAR, level = 99 })
        player:setUnkillable(true)
        player:addKeyItem(battle.keyItem)

        if battle.quest then
            player:addQuest(crystalWar, battle.quest)
            xi.quest.setVar(player, crystalWar, battle.quest, 'Prog', battle.before)
        elseif battle.mission then
            player:addMission(wotg, battle.mission)
            if battle.var then
                xi.mission.setVar(player, wotg, battle.mission, battle.var, battle.before)
            else
                player:setMissionStatus(wotg, battle.before)
            end
        end

        player.entities:gotoAndTrigger(battle.npc)
        player.events:update(battle.event, 1)
        xi.test.world:tick(xi.tick.TIME)
        player.events:finish(battle.event, 4)
        xi.test.world:tick()
        wait(4)
        player.assert:inZone(battle.zone)
        assert(not player:hasKeyItem(battle.keyItem), 'Still has the key item')

        return assert(player:getInstance())
    end

    local function assertWon(name, instance)
        assert(instance:completed(), 'Not won')
        player.events:finish(10000, 0)
        xi.test.world:tick()
        assert(player:getZoneID() ~= battles[name].zone, 'Still in there')

        if battles[name].after then
            assert(getProgress(battles[name]) == battles[name].after, string.format('Progress is %d', getProgress(battles[name])))
        end
    end

    for name, battle in pairs(battles) do
        if battle.foes then
            it(string.format('%s: goes on once it is won', name), function()
                local instance = enter(name)
                for _, foe in ipairs(battle.foes) do
                    assert(not instance:completed(), 'Won too soon')
                    assert(countUp(instance, foe) > 0, string.format('No %s', foe))
                    fell(instance, foe)
                end

                assertWon(name, instance)
            end)
        end
    end

    it('needs the key item, and the right step of the story', function()
        local battle = battles['Blood of Heroes']
        player = xi.test.world:spawnPlayer({ zone = battle.from, job = xi.job.WAR, level = 99 })
        player:addQuest(crystalWar, battle.quest)
        xi.quest.setVar(player, crystalWar, battle.quest, 'Prog', 3)
        player.entities:gotoAndTrigger(battle.npc)
        player.events:expectNotInEvent()

        player:addKeyItem(battle.keyItem)
        xi.quest.setVar(player, crystalWar, battle.quest, 'Prog', 1)
        player.entities:gotoAndTrigger(battle.npc)
        player.events:expectNotInEvent()
    end)

    it('Blood of Heroes: is lost with Excenmille, and there is a new key item tomorrow', function()
        local instance = enter('Blood of Heroes')
        fell(instance, 'Excenmille')
        assert(instance:failed(), 'Not lost')
        player.events:finish(10000, 0)
        xi.test.world:tick()
        assert(getProgress(battles['Blood of Heroes']) == 3, 'Went on')
        assert(xi.quest.getVar(player, crystalWar, battles['Blood of Heroes'].quest, 'Timer') == VanadielUniqueDay() + 1, 'No wait')
    end)

    it('Face of the Future: tombstones protect the colossus and come back', function()
        local instance = enter('Face of the Future')
        local colossus = find(instance, 'Fangmonger_Colossus')
        for _, name in ipairs({ 'Excenmille', 'Maxcimille' }) do
            find(instance, name):setUnkillable(true)
        end

        assert(colossus:getMod(xi.mod.DMG) == -7500, 'Not protected')
        fell(instance, 'Tombstone')
        assert(colossus:getMod(xi.mod.DMG) == 0 and countUp(instance, 'Tombstone') == 0, 'Still protected')
        wait(22)
        assert(countUp(instance, 'Tombstone') == 6, 'They did not come back')
        assert(countUp(instance, 'Bostillette') == 0, 'Here already')
        colossus:setHP(colossus:getMaxHP() * 0.2)
        wait(2)
        assert(countUp(instance, 'Bostillette') == 1, 'She did not come')
    end)

    it('Honor Under Fire: the ahriman is gone while its double is there', function()
        local instance = enter('Honor Under Fire')
        local ahriman  = find(instance, 'Arch_Ahriman')
        ahriman:setHP(ahriman:getMaxHP() * 0.7)
        wait(2)
        assert(ahriman:getStatus() == xi.status.INVISIBLE, 'Still there')

        local doubles = 0
        for _, name in ipairs({ 'Volker', 'Five_Moons', 'Nicolaus' }) do
            doubles = doubles + countUp(instance, name)
        end

        assert(doubles == 1, string.format('%d doubles', doubles))
        for _, name in ipairs({ 'Volker', 'Five_Moons', 'Nicolaus' }) do
            fell(instance, name)
        end

        assert(not instance:completed(), 'Won without the ahriman')
        assert(ahriman:getStatus() == xi.status.UPDATE, string.format('Its status is %d', ahriman:getStatus()))
        fell(instance, 'Arch_Ahriman')
        assert(instance:completed(), 'Not won')
    end)

    it('A Manifest Problem: yagudo keep coming until Laa Yaku fell', function()
        local instance = enter('A Manifest Problem')
        fell(instance, 'Yagudo_Votary')
        wait(40)
        xi.test.world:tick(xi.tick.SPAWN)
        assert(countUp(instance, 'Yagudo_Votary') == 3, string.format('%d came back', countUp(instance, 'Yagudo_Votary')))

        wait(300)
        assert(countUp(instance, 'Laa_Yaku_the_Austere') == 1, 'He did not come')
        fell(instance, 'Laa_Yaku_the_Austere')
        assert(not instance:completed(), 'The others are still up')

        for _, mob in pairs(instance:getMobs()) do
            if mob:isAlive() then
                mob:setHP(0)
            end
        end

        wait(40)
        assertWon('A Manifest Problem', instance)
    end)

    it('Prelude to a Storm: a briefing, three rooms and a report', function()
        local instance = enter('Prelude to a Storm')
        assert(countUp(instance, 'Yagudo_Herald') == 0, 'It began already')
        player.entities:gotoAndTrigger(find(instance, 'Pesoso'))
        player.events:finish(7, 0)
        wait(2)

        for _, room in ipairs({ 'room_1', 'room_2', 'room_3' }) do
            local kills = 0
            while instance:getStage() == ({ room_1 = 2, room_2 = 3, room_3 = 4 })[room] do
                for _, mob in pairs(instance:getMobs()) do
                    if mob:isAlive() then
                        mob:setHP(0)
                        kills = kills + 1
                    end
                end

                wait(10)
                xi.test.world:tick(xi.tick.SPAWN)
                assert(kills < 200, string.format('%s does not end', room))
            end

            assert(kills >= 20, string.format('%s ended after %d', room, kills))
        end

        player.entities:gotoAndTrigger(find(instance, 'Pesoso'))
        player.events:finish(9, 0)
        local reward = math.floor(instance:getTimeLeft() / 600) + 1
        assertWon('Prelude to a Storm', instance)
        assert(xi.mission.getVar(player, wotg, battles['Prelude to a Storm'].mission, 'Option') == reward, 'Wrong reward')
    end)

    it('Storm\'s Crescendo: operatives send back who is not running', function()
        local instance = enter('Storm\'s Crescendo')
        local operatives = {}
        for _, npc in pairs(instance:getNpcs()) do
            if npc:getName() == '2nd_Legion_Scout' or npc:getName() == '7th_Cohors_Engineer' then
                table.insert(operatives, npc)
            end
        end

        assert(#operatives == 24, string.format('%d operatives', #operatives))
        player.entities:gotoAndTrigger(find(instance, 'Antje'))
        player.events:finish(10, 1)
        player.entities:gotoAndTrigger(operatives[1])
        assert(instance:getData().count == 1, 'Did not count')

        player:delStatusEffect(xi.effect.FLEE)
        player.entities:gotoAndTrigger(operatives[2])
        assert(instance:getData().count == 0, 'Did not start over')

        player.entities:gotoAndTrigger(find(instance, 'Antje'))
        player.events:finish(10, 1)
        for _, operative in ipairs(operatives) do
            player.entities:gotoAndTrigger(operative)
        end

        assert(instance:getData().count == 24, string.format('%d charges', instance:getData().count))
        player.entities:gotoAndTrigger(find(instance, 'Antje'))
        player.events:finish(12, 1)
        assertWon('Storm\'s Crescendo', instance)
    end)

    it('Dungeons and Dancers: explosives, firesand and switches bring down walls', function()
        local instance = enter('Dungeons and Dancers')
        local ID       = zones[everbloom]

        local function use(name, event, option)
            player.entities:gotoAndTrigger(type(name) == 'number' and GetNPCByID(name, instance) or find(instance, name))
            player.events:finish(event, option)
        end

        local function isDown(name)
            return find(instance, name):getAnimation() == xi.animation.OPEN_DOOR
        end

        local function countExplosives()
            return player:getItemCount(xi.item.RATSTAIL_EXPLOSIVE)
        end

        assert(countExplosives() == 2 and not isDown('_kee'), 'Wrong beginning')

        -- A switch does nothing before there is firesand on its fuse.
        player.entities:gotoAndTrigger(GetNPCByID(ID.npc.SWITCH_OFFSET + 2, instance))
        player.events:expectNotInEvent()
        use('qm27', 31, 0)
        use('qm27', 34, 1)
        use('qm23', 25, 1)
        assert(isDown('_kee') and countExplosives() == 1, 'The first wall is still there')
        player.entities:gotoAndTrigger(find(instance, 'qm24'))
        player.events:expectNotInEvent()

        fell(instance, 'Goblin_Reaver')
        for _ = 1, 2 do
            use(ID.npc.LEFTOVERS, 100, 101)
        end

        assert(countExplosives() == 3, string.format('%d explosives', countExplosives()))
        use(ID.npc.LEFTOVERS, 100, 101)
        assert(countExplosives() == 3 and instance:getData().left == 1, 'Took a fourth one')

        use(ID.npc.SWITCH_OFFSET + 2, 37, 1)
        assert(isDown('_keh'), 'The switch did nothing')
        use(ID.npc.MAZE_EXIT, 38, 1)
        assertWon('Dungeons and Dancers', instance)
    end)

    it('Fire in the Hole: Adelheid walks on whenever the quadav are gone', function()
        local instance = enter('Fire in the Hole')
        local adelheid = find(instance, 'Adelheid')
        adelheid:setUnkillable(true)

        local function countQuadav()
            local count = 0
            for _, mob in pairs(instance:getMobs()) do
                if mob:isAlive() and string.find(mob:getName(), 'Quadav$') then
                    count = count + 1
                end
            end

            return count
        end

        assert(countQuadav() == 0, 'They are there already')
        player.entities:gotoAndTrigger(adelheid)

        -- People take a step each tick, however much time it skips.
        local waves = {}
        for _ = 1, 4000 do
            if instance:completed() then
                break
            end

            xi.test.world:tick()
            if countQuadav() > 0 then
                table.insert(waves, countQuadav())
                for _, mob in pairs(instance:getMobs()) do
                    if mob:isAlive() and string.find(mob:getName(), 'Quadav$') then
                        mob:setHP(0)
                    end
                end
            end
        end

        assert(table.concat(waves, ' ') == '5 3 7 4 4 3 4 5', string.format('%s, she is at %d, %d, %d', table.concat(waves, ' '), adelheid:getXPos(), adelheid:getYPos(), adelheid:getZPos()))
        assertWon('Fire in the Hole', instance)
    end)

    it('Fire in the Hole: is lost with Adelheid', function()
        local instance = enter('Fire in the Hole')
        fell(instance, 'Adelheid')
        assert(instance:failed(), 'Not lost')
        assert(getProgress(battles['Fire in the Hole']) == 2, 'No new key for them')
    end)

    it('Sins of the Mothers: they follow, wait, flee and get there', function()
        local instance = enter('Sins of the Mothers')
        local nhev     = find(instance, 'Nhev_Befrathi')
        local syu      = find(instance, 'Syu_Befrathi')
        local goblin   = find(instance, 'Goblin_Scrounger')
        local states   = instance:getData().states

        local function walk(x, y, z, ticks)
            player:setPos(x, y, z)
            for _ = 1, ticks do
                xi.test.world:tick()
            end
        end

        player.entities:gotoAndTrigger(nhev)
        walk(110, -0.5, 418, 40)
        assert(nhev:checkDistance(player) < 6, string.format('Nhev is %d away', nhev:checkDistance(player)))
        assert(syu:getXPos() > 130, 'Syu was not asked')

        player.entities:gotoAndTrigger(nhev)
        walk(90, -0.4, 417, 40)
        assert(nhev:getXPos() > 100, 'Nhev did not wait')

        -- A goblin holds her up until it is gone.
        player.entities:gotoAndTrigger(nhev)
        goblin:setPos(nhev:getXPos() + 5, nhev:getYPos(), nhev:getZPos())
        walk(90, -0.4, 417, 40)
        assert(nhev:getXPos() > 100, 'She passed the goblin')
        fell(instance, 'Goblin_Scrounger')
        walk(90, -0.4, 417, 40)
        assert(nhev:checkDistance(player) < 6, 'She does not go on')

        local yagudo = find(instance, 'Yagudo_Kamari')
        yagudo:setPos(nhev:getXPos() + 5, nhev:getYPos(), nhev:getZPos())
        wait(2)
        assert(instance:getData().flights == 1 and not states['Nhev_Befrathi'].follows, 'She did not flee')
        fell(instance, 'Yagudo_Kamari')
        fell(instance, 'Aphotic_Crab')

        -- The way itself takes half an hour.
        nhev:setPos(-210, 0, 180)
        wait(2)
        assert(not instance:completed(), 'Without the daughter')
        syu:setPos(-210, 0, 180)
        wait(2)
        assertWon('Sins of the Mothers', instance)
    end)

    it('Sins of the Mothers: is lost after too many flights', function()
        local instance = enter('Sins of the Mothers')
        instance:getData().flights = 11
        wait(2)
        assert(instance:failed(), 'It goes on')
    end)

    it('refuses a party when someone lacks what it takes', function()
        local battle = battles['Blood of Heroes']
        local member = xi.test.world:spawnPlayer({ zone = battle.from, job = xi.job.WAR, level = 99 })
        player = xi.test.world:spawnPlayer({ zone = battle.from, job = xi.job.WAR, level = 99 })
        player.actions:inviteToParty(member)
        member.actions:acceptPartyInvite()
        player:addKeyItem(battle.keyItem)
        player:addQuest(crystalWar, battle.quest)
        xi.quest.setVar(player, crystalWar, battle.quest, 'Prog', battle.before)
        member.entities:moveTo(battle.npc)
        player.entities:gotoAndTrigger(battle.npc)
        player.events:update(battle.event, 1)
        xi.test.world:tick(xi.tick.TIME)
        player.events:finish(battle.event, 4)
        wait(4)
        player.assert:inZone(battle.from)
    end)

    it('Campaign Op: the soldier has to be into it before the crab falls', function()
        for _, isPatient in ipairs({ false, true }) do
            player = xi.test.world:spawnPlayer({ zone = xi.zone.EAST_RONFAURE_S, job = xi.job.WAR, level = 99 })
            player.entities:gotoAndTrigger('Allied_Ensign')
            player.events:update(200, 1)
            xi.test.world:tick(xi.tick.TIME)
            player.events:finish(200, 4)
            wait(4)
            player.assert:inZone(everbloom)

            local instance = player:getInstance()
            for _, mob in pairs(instance:getMobs()) do
                mob:setUnkillable(true)
            end

            wait(isPatient and 280 or 100)
            assert(not instance:completed() and not instance:failed(), 'Over already')
            find(instance, 'Trained_Crab'):setUnkillable(false)
            fell(instance, 'Trained_Crab')
            assert(instance:completed() == isPatient and instance:failed() ~= isPatient, 'Wrong outcome')
        end
    end)
end)
