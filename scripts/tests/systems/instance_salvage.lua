-----------------------------------
-- Getting into the four Remnants and out of the two that can be finished.
-----------------------------------
local remnants =
{
    arrapago_remnants   = { area = xi.zone.ARRAPAGO_REMNANTS,   npc = '_20u', event = 408, fireflies = xi.item.CAGE_OF_A_REMNANTS_FIREFLIES },
    bhaflau_remnants    = { area = xi.zone.BHAFLAU_REMNANTS,    npc = '_20w', event = 409, fireflies = xi.item.CAGE_OF_B_REMNANTS_FIREFLIES },
    silver_sea_remnants = { area = xi.zone.SILVER_SEA_REMNANTS, npc = '_20t', event = 410, fireflies = xi.item.CAGE_OF_S_REMNANTS_FIREFLIES },
    zhayolm_remnants    = { area = xi.zone.ZHAYOLM_REMNANTS,    npc = '_20v', event = 407, fireflies = xi.item.CAGE_OF_Z_REMNANTS_FIREFLIES },
}

local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Salvage', function()
    after_each(scriptErrors.assertNoneInInstances)

    ---@type CClientEntityPair
    local player

    local function enter(name)
        local record = remnants[name]

        player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS, level = 75 })
        player:addKeyItem(xi.keyItem.REMNANTS_PERMIT)

        player.entities:gotoAndTrigger(record.npc)
        player.events:update(record.event, bit.lshift(2, 18))
        xi.test.world:tick(xi.tick.TIME)
        player.events:finish(record.event, 4)
        xi.test.world:tick()
        player.assert:inZone(record.area)

        -- What a player gets on arrival is handed out shortly after the zone change.
        for _ = 1, 3 do
            xi.test.world:tick()
        end

        player.events:expect({ eventId = 101 })
        player:setUnkillable(true)

        return assert(player:getInstance(), 'No instance')
    end

    for name, record in pairs(remnants) do
        it(string.format('%s seals the player and takes the permit', name), function()
            local instance = enter(name)
            assert(instance:getName() == name and instance:getStage() == 1, 'Not on the first floor')

            player.assert.no:hasKI(xi.keyItem.REMNANTS_PERMIT)
            player.assert:hasEffect(xi.effect.ENCUMBRANCE_I)
            player.assert:hasEffect(xi.effect.DEBILITATION)
            assert(player:hasItem(record.fireflies, xi.inv.TEMP_ITEMS), 'No fireflies')
        end)

        it(string.format('%s sends the player back on a loss', name), function()
            enter(name):fail()
            player.events:expect({ eventId = 1 })
            player.assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
        end)
    end

    it('takes the whole alliance in', function()
        local players = {}
        for i = 1, 4 do
            players[i] = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS, level = 75 })
            players[i]:addKeyItem(xi.keyItem.REMNANTS_PERMIT)
            players[i].entities:moveTo('_20v')
        end

        for i = 1, 3, 2 do
            players[i].actions:inviteToParty(players[i + 1])
            players[i + 1].actions:acceptPartyInvite()
        end

        players[1].actions:formAlliance(players[3])
        players[3].actions:acceptPartyInvite()

        players[1].entities:gotoAndTrigger('_20v')
        players[1].events:update(407, bit.lshift(2, 18))
        xi.test.world:tick(xi.tick.TIME)
        players[1].events:finish(407, 4)
        xi.test.world:tick()

        for i = 1, 4 do
            players[i].assert:inZone(xi.zone.ZHAYOLM_REMNANTS)
        end

        assert(#players[1]:getInstance():getChars() == 4, 'The alliance is not in one run')
    end)

    -- The chariot opens the way out, and the run ends when someone takes it.
    local exits =
    {
        bhaflau_remnants = { boss = 'Long-Bowed_Chariot', stage = 5, area = 9,  at = { -380, 380 }, event = 208 },
        zhayolm_remnants = { boss = 'Battleclad_Chariot', stage = 7, area = 12, at = { -380, 500 }, event = 211 },
    }

    for name, exit in pairs(exits) do
        it(string.format('%s ends at the exit and not when the chariot dies', name), function()
            local instance = enter(name)
            instance:setStage(exit.stage)
            instance:setLocalVar('exitPoint', exit.area)

            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() == exit.boss then
                    SpawnMob(mob:getID(), instance)
                    player:claimAndKillMob(mob)
                end
            end

            xi.test.world:skipTime(30)
            assert(not instance:completed(), 'The chariot ended the run')
            player.assert:inZone(remnants[name].area)

            player:setPos(exit.at[1], 0, exit.at[2])
            xi.test.world:tick(xi.tick.TRIGGER_AREAS)
            player.events:expect({ eventId = exit.event, finishOption = 1 })
            assert(instance:completed(), 'The exit did not end the run')
            player.events:expect({ eventId = 1 })
            player.assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
        end)
    end

    describe('Zhayolm Remnants, floor by floor', function()
        local instance

        local function up(name)
            local count = 0
            for _, mob in pairs(instance:getMobs()) do
                if mob:isAlive() and mob:getName() == name then
                    count = count + 1
                end
            end

            return count
        end

        local function kill(name)
            local mobs = {}
            for _, mob in pairs(instance:getMobs()) do
                if mob:isAlive() and mob:getName() == name then
                    table.insert(mobs, mob)
                end
            end

            for _, mob in ipairs(mobs) do
                player:claimAndKillMob(mob)
            end

            for _ = 1, 2 do
                xi.test.world:skipTime(1)
            end
        end

        -- As the transporters do.
        local function ride(event)
            instance:setLocalVar('stageComplete', instance:getStage())
            player:startEvent(event)
            player.events:update(event, 1)
            player.events:finish(event, 1)
            xi.test.world:skipTime(11)
        end

        before_each(function()
            instance = enter('zhayolm_remnants')
        end)

        it('sends a poroggo for each family of the first floor', function()
            assert(up('Puk') == 16 and up('Poroggo_Gent') == 0, 'Wrong first floor')
            kill('Puk')
            assert(up('Poroggo_Gent') == 1, 'No poroggo')
        end)

        -- Every path has its own family and boss.
        local paths =
        {
            [200] = { family = 'Draco_Lizard', boss = 'Mamool_Ja_Savant' },
            [201] = { family = 'Draco_Lizard', boss = 'Mamool_Ja_Zenist' },
            [202] = { family = 'Wyvern',       boss = 'Mamool_Ja_Spearman' },
            [203] = { family = 'Wyvern',       boss = 'Mamool_Ja_Bounder' },
        }

        for event, path in pairs(paths) do
            it(string.format('opens the second floor when the %s of path %d falls', path.boss, event - 199), function()
                ride(event)
                assert(instance:getStage() == 2 and instance:getProgress() == event - 199, 'Wrong path')
                assert(up(path.family) == 8 and up('Puk') == 0, 'Wrong mobs')
                kill(path.family)
                assert(up(path.boss) == 1, 'No boss')
                kill(path.boss)
                assert(instance:getLocalVar('stageComplete') == 2, 'Not open')
                assert(up('Draco_Lizard') + up('Wyvern') == 24, 'The other three are not up')
            end)
        end

        it('goes on to the third floor and takes one of two paths north', function()
            ride(200)
            ride(204)
            assert(instance:getStage() == 3 and up('Mamool_Ja_Mimicker') == 12, 'Wrong third floor')
            ride(206)
            assert(instance:getStage() == 4 and instance:getProgress() >= 2, 'Wrong fourth floor')
            assert(up('Mamool_Ja_Mimicker') == 2 and up('Poroggo_Gent') == 12, 'Wrong mobs')
        end)

        it('refuses a transporter the floor does not have', function()
            ride(209)
            assert(instance:getStage() == 1, 'Skipped floors')
        end)
    end)
end)
