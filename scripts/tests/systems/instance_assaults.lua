-----------------------------------
-- What wins and loses each assault. The rules all of them share are in instance_flow.lua.
-----------------------------------

local assaults =
{
    golden_salvage =
    {
        mission  = xi.assault.mission.GOLDEN_SALVAGE,
        orders   = xi.keyItem.ILRUSI_ASSAULT_ORDERS,
        area     = xi.zone.ILRUSI_ATOLL,
        entrance = { zone = xi.zone.ARRAPAGO_REEF, npc = '_jic', event = 219 },
    },

    extermination =
    {
        mission  = xi.assault.mission.EXTERMINATION,
        orders   = xi.keyItem.ILRUSI_ASSAULT_ORDERS,
        area     = xi.zone.ILRUSI_ATOLL,
        entrance = { zone = xi.zone.ARRAPAGO_REEF, npc = '_jic', event = 219 },
    },

    excavation_duty =
    {
        mission  = xi.assault.mission.EXCAVATION_DUTY,
        orders   = xi.keyItem.LEBROS_ASSAULT_ORDERS,
        area     = xi.zone.LEBROS_CAVERN,
        entrance = { zone = xi.zone.MOUNT_ZHAYOLM, npc = '_1p3', event = 203 },
    },

    troll_fugitives =
    {
        mission  = xi.assault.mission.TROLL_FUGITIVES,
        orders   = xi.keyItem.LEBROS_ASSAULT_ORDERS,
        area     = xi.zone.LEBROS_CAVERN,
        entrance = { zone = xi.zone.MOUNT_ZHAYOLM, npc = '_1p3', event = 203 },
    },

    wamoura_farm_raid =
    {
        mission  = xi.assault.mission.WAMOURA_FARM_RAID,
        orders   = xi.keyItem.LEBROS_ASSAULT_ORDERS,
        area     = xi.zone.LEBROS_CAVERN,
        entrance = { zone = xi.zone.MOUNT_ZHAYOLM, npc = '_1p3', event = 203 },
    },

    leujaoam_cleansing =
    {
        mission  = xi.assault.mission.LEUJAOAM_CLEANSING,
        orders   = xi.keyItem.LEUJAOAM_ASSAULT_ORDERS,
        area     = xi.zone.LEUJAOAM_SANCTUM,
        entrance = { zone = xi.zone.CAEDARVA_MIRE, npc = '_272', event = 140 },
    },

    imperial_agent_rescue =
    {
        mission  = xi.assault.mission.IMPERIAL_AGENT_RESCUE,
        orders   = xi.keyItem.MAMOOL_JA_ASSAULT_ORDERS,
        area     = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
        entrance = { zone = xi.zone.BHAFLAU_THICKETS, npc = '_1g2', event = 505 },
    },

    preemptive_strike =
    {
        mission  = xi.assault.mission.PREEMPTIVE_STRIKE,
        orders   = xi.keyItem.MAMOOL_JA_ASSAULT_ORDERS,
        area     = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
        entrance = { zone = xi.zone.BHAFLAU_THICKETS, npc = '_1g2', event = 505 },
    },

    seagull_grounded =
    {
        mission  = xi.assault.mission.SEAGULL_GROUNDED,
        orders   = xi.keyItem.PERIQIA_ASSAULT_ORDERS,
        area     = xi.zone.PERIQIA,
        entrance = { zone = xi.zone.CAEDARVA_MIRE, npc = '_273', event = 143 },
    },
}

local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Assaults', function()
    after_each(scriptErrors.assertNoneInInstances)

    ---@type CClientEntityPair
    local player

    -- capIndex is the level cap the leader picks: 1 is 70, 2 is 60 and 3 is 50.
    local function enter(name, capIndex)
        local assault  = assaults[name]
        local entrance = assault.entrance

        xi.test.world:setSetting('main.ASSAULT_MINIMUM', 1)
        player = xi.test.world:spawnPlayer({ zone = entrance.zone, job = xi.job.WAR, level = 75 })
        player:addAssault(assault.mission)
        player:addKeyItem(assault.orders)
        player:addKeyItem(xi.keyItem.ASSAULT_ARMBAND)

        player.entities:gotoAndTrigger(entrance.npc)
        player.events:update(entrance.event, bit.lshift(1, 18) + (capIndex or 0))
        xi.test.world:tick(xi.tick.TIME)
        player.events:finish(entrance.event, 4)
        xi.test.world:tick()
        player.assert:inZone(assault.area)

        -- What a player gets on arrival is handed out shortly after the zone change.
        for _ = 1, 3 do
            xi.test.world:tick()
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

    -- Kills them one at a time. The run may not be won before the last one.
    local function killAll(instance, mobs)
        for index, mob in ipairs(mobs) do
            assert(not instance:completed(), string.format('Won with %d left', #mobs - index + 1))
            player:claimAndKillMob(mob)
        end

        -- Some only count once the body is gone.
        xi.test.world:skipTime(30)
    end

    for name, assault in pairs(assaults) do
        it(string.format('%s pays and lets the player out at the Rune of Release', name), function()
            local instance = enter(name)
            local rune     = assert(GetNPCByID(zones[assault.area].npc.RUNE_OF_RELEASE, instance))
            local points   = instance:getAssault().points
            local area     = xi.assault.missionToArea[assault.mission]
            assert(rune:getStatus() ~= xi.status.NORMAL, 'The rune is out at the start')
            assert(points > 0, 'It pays nothing')
            assert(#instance:getAssault().appraisal == 1, 'The lockbox has no unappraised item')

            instance:complete()
            player.entities:gotoAndTrigger(rune)
            player.events:finish(100, 1)

            -- The leader gets 10% more and a first win 50% more.
            assert(player:getAssaultPoint(area) == math.floor(points * 1.1 * 1.5), string.format('Paid %d', player:getAssaultPoint(area)))
            player.events:expect({ eventId = 102 })
            player.assert:inZone(assault.entrance.zone)
        end)

        it(string.format('%s lowers its mobs with the level cap', name), function()
            for _, mob in pairs(enter(name, 3):getMobs()) do
                if mob:isAlive() then
                    assert(mob:getMainLvl() <= 60, string.format('%s is level %d', mob:getName(), mob:getMainLvl()))
                end
            end
        end)
    end

    it('Leujaoam Cleansing is won by killing the worms', function()
        local instance = enter('leujaoam_cleansing')
        local worms    = findAlive(instance, 'Leujaoam_Worm')
        assert(#worms == 15, string.format('%d worms', #worms))

        killAll(instance, worms)
        assert(instance:completed(), 'Not won')
    end)

    it('Troll Fugitives is won by killing the trolls', function()
        local instance = enter('troll_fugitives')
        local trolls   = findAlive(instance, 'Broken_Troll_Soldier')
        assert(#trolls == 15, string.format('%d trolls', #trolls))

        killAll(instance, trolls)
        assert(instance:completed(), 'Not won')
    end)

    it('Wamoura Farm Raid is won by killing the wamouracampas', function()
        local instance = enter('wamoura_farm_raid')
        local campas   = findAlive(instance, 'Ranch_Wamouracampa')
        assert(#campas == 17, string.format('%d wamouracampas', #campas))

        killAll(instance, campas)
        assert(instance:completed(), 'Not won')
    end)

    it('Preemptive Strike does not need the puks killed', function()
        local instance     = enter('preemptive_strike')
        local executioners = findAlive(instance, 'Mamool_Ja_Executioner')
        assert(#executioners == 13, string.format('%d executioners', #executioners))

        killAll(instance, executioners)
        assert(#findAlive(instance, 'Puk_Executioner') == 7, 'The puks are gone')
        assert(instance:completed(), 'Not won')
    end)

    it('Extermination raises one of the carrion as undead', function()
        local instance = enter('extermination')
        local carrion  = findAlive(instance, 'Carrion')
        assert(#carrion == 20, string.format('%d carrion', #carrion))
        assert(#findAlive(instance, 'Undead') == 0, 'An undead is up at the start')

        killAll(instance, carrion)
        assert(not instance:completed(), 'Won with the undead up')

        local undead = findAlive(instance, 'Undead')
        assert(#undead == 1, string.format('%d undead', #undead))

        killAll(instance, undead)
        assert(instance:completed(), 'Not won')
    end)

    it('Excavation Duty is won by breaking the five rocks', function()
        local ID       = zones[xi.zone.LEBROS_CAVERN]
        local instance = enter('excavation_duty')
        local rocks    = {}
        for offset = 1, 9, 2 do
            table.insert(rocks, GetMobByID(ID.mob.BRITTLE_ROCK + offset, instance))
        end

        killAll(instance, rocks)
        assert(instance:completed(), 'Not won')
        assert(GetNPCByID(ID.npc._jr1, instance):getAnimation() == xi.animation.OPEN_DOOR, 'The way is still shut')
        assert(#findAlive(instance, 'Volcanic_Bomb') == 8, 'The bombs are gone')
    end)

    it('Golden Salvage is won by opening the chest with the figurehead', function()
        local ID       = zones[xi.zone.ILRUSI_ATOLL]
        local instance = enter('golden_salvage')
        local chestId  = instance:getLocalVar('[Chest]NonMimicId')
        assert(#findAlive(instance, 'Cursed_Chest') == 12, 'Not every chest is out')

        local mimic = assert(GetMobByID(chestId == ID.mob.CURSED_CHEST and chestId + 1 or ID.mob.CURSED_CHEST, instance))
        player.entities:gotoAndTrigger(mimic)
        xi.test.world:skipTime(30)
        assert(mimic:getLocalVar('[Chest]Revealed') == 1, 'The mimic did not show itself')
        assert(not instance:completed(), 'A mimic won the run')

        player:claimAndKillMob(mimic)
        player.entities:gotoAndTrigger(assert(GetMobByID(chestId, instance)))
        xi.test.world:skipTime(15)
        assert(not instance:completed(), 'Won before the chest is gone')
        xi.test.world:skipTime(10)
        assert(instance:completed(), 'Not won')
    end)

    it('Imperial Agent Rescue is won by finding the agent', function()
        local ID       = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
        local instance = enter('imperial_agent_rescue')
        local agent    = assert(GetNPCByID(ID.npc.BRUJEEL, instance))
        local hatchId  = instance:getLocalVar('brujeelHatch')
        assert(#findAlive(instance, 'Mamool_Ja_Warder') == 11, 'Not every warder is up')
        assert(#findAlive(instance, 'Dilapidated_Gate') == 3, 'Not every gate is up')

        for _, id in ipairs({ ID.npc._JUL, ID.npc._JUM, ID.npc._JUN }) do
            if id ~= hatchId then
                player.entities:gotoAndTrigger(assert(GetNPCByID(id, instance)))
            end
        end

        xi.test.world:skipTime(40)
        assert(agent:getStatus() ~= xi.status.NORMAL, 'The agent is behind the wrong hatch')
        assert(not instance:completed(), 'An empty room won the run')

        player.entities:gotoAndTrigger(assert(GetNPCByID(hatchId, instance)))
        xi.test.world:skipTime(5)
        assert(agent:getStatus() == xi.status.NORMAL, 'The agent did not come out')
        assert(not instance:completed(), 'Won before the agent left')
        xi.test.world:skipTime(30)
        assert(instance:completed(), 'Not won')
    end)

    describe('Seagull Grounded', function()
        -- Runs up to the time limit in steps of 400 ms. The player stays with the prisoner for the first steps given.
        local function escort(instance, escortedSteps)
            local excaliace = assert(GetMobByID(zones[xi.zone.PERIQIA].mob.EXCALIACE, instance))
            local offset    = GetSystemTime() - xi.test.world:getSteadyTime()

            -- The simulation only moves the steady clock.
            stub('GetSystemTime', function()
                return math.floor(offset + xi.test.world:getSteadyTime())
            end)

            for step = 1, 4400 do
                if instance:completed() or instance:failed() then
                    break
                end

                if step <= escortedSteps then
                    player:setPos(excaliace:getXPos() + 4, excaliace:getYPos(), excaliace:getZPos())
                end

                xi.test.world:tick()
            end

            -- He is done walking, so the run did not just run out of time.
            assert(excaliace:getLocalVar('state') == 5, 'He is still on his way')
        end

        it('is won by escorting the prisoner to the holding area', function()
            local instance = enter('seagull_grounded')
            assert(#findAlive(instance, 'Debaucher') == 3, 'Not every Debaucher is up')
            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() ~= 'Excaliace' then
                    DespawnMob(mob:getID(), instance)
                end
            end

            escort(instance, 4400)

            assert(instance:completed(), 'Not won')
        end)

        it('is lost when the prisoner gets away', function()
            local instance = enter('seagull_grounded')

            escort(instance, 12)

            assert(instance:failed(), 'Not lost')
            player.events:expect({ eventId = 102 })
            player.assert:inZone(xi.zone.CAEDARVA_MIRE)
        end)
    end)
end)
