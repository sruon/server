-----------------------------------
-- What gets a player into the mission and quest instances, and what wins them.
-- The rules all of them share are in instance_flow.lua.
-----------------------------------
local toau   = xi.mission.id.toau
local urhgan = xi.quest.id.ahtUrhgan

local instances =
{
    shades_of_vengeance =
    {
        area     = xi.zone.PERIQIA,
        entrance = { zone = xi.zone.CAEDARVA_MIRE, npc = '_273', event = 143, slot = 2 },
        keyItem  = xi.keyItem.PERIQIA_ASSAULT_AREA_ENTRY_PERMIT,
        mobs     = 10,
        prepare  = function(player)
            player:addMission(xi.mission.log_id.TOAU, toau.SHADES_OF_VENGEANCE)
        end,
    },

    path_of_darkness =
    {
        area     = xi.zone.NYZUL_ISLE,
        entrance = { zone = xi.zone.ALZADAAL_UNDERSEA_RUINS, npc = '_20m', event = 405, slot = 2 },
        keyItem  = xi.keyItem.NYZUL_ISLE_ROUTE,
        mobs     = 2,
        prepare  = function(player)
            player:addMission(xi.mission.log_id.TOAU, toau.PATH_OF_DARKNESS)
            player:setMissionStatus(xi.mission.log_id.TOAU, 1)
        end,
    },

    nashmeiras_plea =
    {
        area     = xi.zone.NYZUL_ISLE,
        entrance = { zone = xi.zone.ALZADAAL_UNDERSEA_RUINS, npc = '_20m', event = 405, slot = 3 },
        keyItem  = xi.keyItem.MYTHRIL_MIRROR,
        mobs     = 2,
        prepare  = function(player)
            player:addMission(xi.mission.log_id.TOAU, toau.NASHMEIRAS_PLEA)
            player:setMissionStatus(xi.mission.log_id.TOAU, 1)
        end,
    },

    waking_the_colossus =
    {
        area     = xi.zone.NYZUL_ISLE,
        entrance = { zone = xi.zone.ALZADAAL_UNDERSEA_RUINS, npc = '_20m', event = 405, slot = 5 },
        keyItem  = xi.keyItem.LIGHTNING_CELL,
        mobs     = 1,
        prepare  = function(player)
            player:addQuest(xi.questLog.AHT_URHGAN, urhgan.WAKING_THE_COLOSSUS)
            xi.quest.setVar(player, xi.questLog.AHT_URHGAN, urhgan.WAKING_THE_COLOSSUS, 'Prog', 3)
        end,
    },

    against_all_odds =
    {
        area     = xi.zone.THE_ASHU_TALIF,
        entrance = { zone = xi.zone.ARRAPAGO_REEF, npc = 'Cutter', event = 221, slot = 3 },
        keyItem  = xi.keyItem.LIFE_FLOAT,
        mobs     = 2,
        prepare  = function(player)
            player:addQuest(xi.questLog.AHT_URHGAN, urhgan.AGAINST_ALL_ODDS)
            xi.quest.setVar(player, xi.questLog.AHT_URHGAN, urhgan.AGAINST_ALL_ODDS, 'Prog', 1)
        end,
    },

    behind_the_sluices =
    {
        area     = xi.zone.RALA_WATERWAYS_U,
        entrance = { zone = xi.zone.RALA_WATERWAYS, npc = 'Antiquated_Sluice_Gate', event = 5511, slot = 0, confirm = 8 },
        keyItem  = xi.keyItem.WATERWAY_FACILITY_CRANK,
        mobs     = 5,
        prepare  = function(player)
            player:addMission(xi.mission.log_id.SOA, xi.mission.id.soa.BEHIND_THE_SLUICES)
            player:setMissionStatus(xi.mission.log_id.SOA, 2)
        end,
    },
}

local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Mission and quest instances', function()
    after_each(scriptErrors.assertNoneInInstances)

    ---@type CClientEntityPair
    local player

    local function enter(name)
        local record   = instances[name]
        local entrance = record.entrance

        player = xi.test.world:spawnPlayer({ zone = entrance.zone, job = xi.job.WAR, level = 75 })
        record.prepare(player)
        player:addKeyItem(record.keyItem)

        player.entities:gotoAndTrigger(entrance.npc)
        player.events:update(entrance.event, bit.lshift(entrance.slot, 18))
        xi.test.world:tick(xi.tick.TIME)
        player.events:finish(entrance.event, entrance.confirm or 4)
        xi.test.world:tick()
        player.assert:inZone(record.area)

        -- What a player gets on arrival is handed out shortly after the zone change.
        for _ = 1, 3 do
            xi.test.world:tick()
        end

        if record.area == xi.zone.NYZUL_ISLE then
            player.events:expect({ eventId = 51 })
        end

        player:setUnkillable(true)

        local instance = assert(player:getInstance(), 'No instance')
        assert(instance:getName() == name, string.format('Got %s', instance:getName()))

        return instance
    end

    local function findAlive(instance, pattern)
        local found = {}
        for _, mob in pairs(instance:getMobs()) do
            if mob:isAlive() and string.find(mob:getName(), pattern) then
                table.insert(found, mob)
            end
        end

        return found
    end

    -- One skip is a single tick, and deaths and despawns take a few.
    local function pass(seconds)
        for _ = 1, seconds do
            xi.test.world:skipTime(1)
        end
    end

    -- claimAndKillMob() wants the body gone, and some of these leave theirs behind.
    local function killInPlace(mob)
        mob:updateClaim(player)
        mob:setHP(0)
        pass(2)
    end

    -- Hurts a mob that gives in before it dies.
    local function weaken(mob, percent)
        player:setPos(mob:getXPos() + 2, mob:getYPos(), mob:getZPos())
        mob:updateEnmity(player)
        pass(3)
        mob:setHP(math.floor(mob:getMaxHP() * percent / 100))
        pass(6)
    end

    for name, record in pairs(instances) do
        it(string.format('%s takes the key item and starts with its mobs up', name), function()
            local instance = enter(name)
            player.assert.no:hasKI(record.keyItem)

            local alive = findAlive(instance, '')
            assert(#alive == record.mobs, string.format('%d mobs up', #alive))
            assert(not instance:completed(), 'Won at the start')
        end)

        it(string.format('%s turns away a player without the key item', name), function()
            player = xi.test.world:spawnPlayer({ zone = record.entrance.zone, level = 75 })
            record.prepare(player)
            player.entities:gotoAndTrigger(record.entrance.npc)
            player.events:expectNotInEvent()
        end)

        it(string.format('%s sends the player back on a loss', name), function()
            enter(name):fail()

            local outcome = { nashmeiras_plea = 1, path_of_darkness = 1, waking_the_colossus = 1, against_all_odds = 102, shades_of_vengeance = 102 }
            if outcome[name] then
                player.events:expect({ eventId = outcome[name] })
            else
                xi.test.world:tick()
            end

            player.assert:inZone(record.entrance.zone)
        end)
    end

    describe('Shades of Vengeance', function()
        it('is won by the third kill', function()
            local instance = enter('shades_of_vengeance')
            local lamiae   = findAlive(instance, 'K23H1')

            player:claimAndKillMob(lamiae[1])
            player:claimAndKillMob(lamiae[2])
            pass(30)
            assert(not instance:completed(), 'Won after two')

            player:claimAndKillMob(lamiae[3])
            assert(instance:completed(), 'Not won after three')
            assert(player:getMissionStatus(xi.mission.log_id.TOAU) == 1, 'The mission did not move on')
            player.events:expect({ eventId = 102 })
            player.assert:inZone(xi.zone.CAEDARVA_MIRE)
        end)

        it('makes the player wait for a new permit after a loss', function()
            enter('shades_of_vengeance'):fail()
            assert(player:getCharVar('Mission[4][30]Timer') == VanadielUniqueDay() + 1, 'No wait')
        end)
    end)

    describe('Path of Darkness', function()
        -- The stage ends with whoever leaves last, Amnaf or a gear.
        for _, amnafLast in ipairs({ true, false }) do
            it(string.format('goes through its three stages with %s last', amnafLast and 'Amnaf' or 'a gear'), function()
                local ID       = zones[xi.zone.NYZUL_ISLE]
                local instance = enter('path_of_darkness')

                -- The run is lost without her, and these fights drag on.
                GetMobByID(ID.mob.NAJA_SALAHEEM, instance):setUnkillable(true)

                for stage, percent in ipairs({ 45, 15 }) do
                    assert(instance:getStage() == stage, string.format('Stage %d, not %d', instance:getStage(), stage))

                    local amnaf = assert(GetMobByID(ID.mob.AMNAF_BLU, instance))
                    assert(amnaf:isAlive(), string.format('Amnaf is not up in stage %d', stage))
                    weaken(amnaf, 100)

                    local gears = findAlive(instance, 'Imperial_Gear')
                    assert(#gears == 4, string.format('%d gears in stage %d', #gears, stage))

                    if not amnafLast then
                        weaken(amnaf, percent)
                        assert(not amnaf:isAlive(), 'Amnaf did not give in')
                    end

                    for _, gear in ipairs(gears) do
                        assert(instance:getStage() == stage, 'The stage ended with a gear up')
                        player:claimAndKillMob(gear)
                    end

                    if amnafLast then
                        assert(instance:getStage() == stage, 'The stage ended with Amnaf up')
                        weaken(amnaf, percent)
                    end
                end

                assert(instance:getStage() == 3, 'Not in the last stage')
                assert(#findAlive(instance, 'Amnaf_BLU') == 0, 'Amnaf is still up')
                assert(GetNPCByID(ID.npc.DOOR_OFFSET + 8, instance):getAnimation() == xi.animation.OPEN_DOOR, 'The way is shut')
                assert(not instance:completed(), 'Won early')

                player:claimAndKillMob(assert(GetMobByID(ID.mob.AMNAF_PSYCHEFLAYER, instance)))
                pass(30)
                player.assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
                assert(player:getMissionStatus(xi.mission.log_id.TOAU) == 2, 'The mission did not move on')
            end)
        end

        it('is lost when Naja falls', function()
            local ID       = zones[xi.zone.NYZUL_ISLE]
            local instance = enter('path_of_darkness')

            GetMobByID(ID.mob.NAJA_SALAHEEM, instance):setHP(0)
            pass(2)
            assert(instance:failed(), 'Not lost')
        end)
    end)

    it("Nashmeira's Plea wakes Alexander after Raubahn's third fall and Razfahd's retreat", function()
        local ID       = zones[xi.zone.NYZUL_ISLE]
        local instance = enter('nashmeiras_plea')
        local raubahn  = assert(GetMobByID(ID.mob.RAUBAHN, instance))

        for fall = 1, 3 do
            assert(raubahn:isAlive(), string.format('Raubahn did not get up for round %d', fall))
            killInPlace(raubahn)
            pass(20)
        end

        assert(#findAlive(instance, 'Alexander') == 0, 'Alexander woke up early')
        weaken(assert(GetMobByID(ID.mob.RAZFAHD, instance)), 45)
        assert(#findAlive(instance, 'Alexander') == 1, 'Alexander is not up')
        assert(not instance:completed(), 'Won early')
        player.events:expect({ eventId = 203 })

        player:claimAndKillMob(assert(GetMobByID(ID.mob.ALEXANDER, instance)))
        pass(30)
        player.assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
        assert(player:getMissionStatus(xi.mission.log_id.TOAU) == 2, 'The mission did not move on')
    end)

    it('Waking the Colossus is won by killing Alexander', function()
        local ID       = zones[xi.zone.NYZUL_ISLE]
        local instance = enter('waking_the_colossus')

        player:claimAndKillMob(assert(GetMobByID(ID.mob.ALEXANDER_WTC, instance)))
        pass(30)
        assert(instance:completed(), 'Not won')
        assert(xi.quest.getVar(player, xi.questLog.AHT_URHGAN, urhgan.WAKING_THE_COLOSSUS, 'Prog') == 4, 'The quest did not move on')
        player.events:expect({ eventId = 1 })
        player.assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
    end)

    it('Against All Odds is won by killing Gowam and Yazquhl', function()
        local ID       = zones[xi.zone.THE_ASHU_TALIF]
        local instance = enter('against_all_odds')

        killInPlace(assert(GetMobByID(ID.mob.GOWAM, instance)))
        assert(not instance:completed(), 'Won with Yazquhl up')
        killInPlace(assert(GetMobByID(ID.mob.YAZQUHL, instance)))
        assert(instance:completed(), 'Not won')
        assert(xi.quest.getVar(player, xi.questLog.AHT_URHGAN, urhgan.AGAINST_ALL_ODDS, 'Prog') == 2, 'The quest did not move on')
        player.events:expect({ eventId = 102 })
        player.assert:inZone(xi.zone.ARRAPAGO_REEF)
    end)

    describe('Behind the Sluices', function()
        it('is won by killing the four enemies', function()
            local instance = enter('behind_the_sluices')
            local ID       = zones[xi.zone.RALA_WATERWAYS_U]

            for _, mob in ipairs(findAlive(instance, '')) do
                if mob:getID() ~= ID.mob.ARCIELA_BTS then
                    assert(not instance:completed(), 'Won early')
                    player:claimAndKillMob(mob)
                end
            end

            pass(3)
            assert(instance:completed(), 'Not won')
            assert(player:getMissionStatus(xi.mission.log_id.SOA) == 3, 'The mission did not move on')
            player.events:expect({ eventId = 1000 })
            player.assert:inZone(xi.zone.RALA_WATERWAYS)
        end)

        it('is lost when Arciela falls', function()
            local instance = enter('behind_the_sluices')

            -- Nobody plays an event, so the run is gone right after.
            GetMobByID(zones[xi.zone.RALA_WATERWAYS_U].mob.ARCIELA_BTS, instance):setHP(0)
            pass(3)
            player.assert:inZone(xi.zone.RALA_WATERWAYS)
            assert(player:getMissionStatus(xi.mission.log_id.SOA) == 2, 'The mission moved on')
        end)

        it('has its enemies run to someone for their weapon skills', function()
            local instance   = enter('behind_the_sluices')
            local mistdagger = findAlive(instance, 'Mistdagger')[1]

            weaken(mistdagger, 100)
            mistdagger:setTP(3000)
            pass(10)
            assert(mistdagger:getTP() < 3000, 'No weapon skill')
        end)
    end)
end)
