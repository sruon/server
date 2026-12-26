-----------------------------------
-- One way in for every other instanced system. Their fights are placeholders.
-----------------------------------
local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Instance entrances', function()
    after_each(scriptErrors.assertNoneInInstances)

    ---@type CClientEntityPair[]
    local party

    local function spawnParty(size, zoneId, npcName, keyItem)
        party = {}
        for i = 1, size do
            party[i] = xi.test.world:spawnPlayer({ zone = zoneId, job = xi.job.WAR, level = 99 })
            party[i].entities:moveTo(npcName)

            if keyItem then
                party[i]:addKeyItem(keyItem)
            end

            if i > 1 then
                party[1].actions:inviteToParty(party[i])
                party[i].actions:acceptPartyInvite()
            end
        end
    end

    local function wait(seconds)
        for _ = 1, seconds do
            xi.test.world:skipTime(1)
        end
    end

    local function arrive(zoneId)
        xi.test.world:tick()
        wait(4)

        for _, player in ipairs(party) do
            player.assert:inZone(zoneId)
        end

        return assert(party[1]:getInstance())
    end

    -- Entrances the client polls. The option has the content number, and what goes with it above bit 16.
    local function pollIn(npcName, event, option, zoneId)
        party[1].entities:gotoAndTrigger(npcName)
        party[1].events:update(event, option)
        xi.test.world:tick(xi.tick.TIME)
        party[1].events:finish(event, 8)

        return arrive(zoneId)
    end

    local function queueIn(npcName, event, option, zoneId)
        party[1].entities:gotoAndTrigger(npcName)
        party[1].events:update(event, option)
        party[1].events:finish(event, 0)
        wait(6)
        party[1].entities:gotoAndTrigger(npcName)
        party[1].events:update(event + 4, 1)
        xi.test.world:tick(xi.tick.TIME)
        party[1].events:finish(event + 4, 2)

        for i = 2, #party do
            party[i].events:finish(event + 1, 0)
        end

        return arrive(zoneId)
    end

    -- Only those that are up now. The next ones can come while these fall.
    local function clear(instance)
        local mobs = {}
        for _, mob in pairs(instance:getMobs()) do
            if mob:isAlive() then
                table.insert(mobs, mob)
            end
        end

        for _, mob in ipairs(mobs) do
            party[1]:claimAndKillMob(mob)
        end

        wait(2)
    end

    local function up(instance)
        local names = {}
        for _, mob in pairs(instance:getMobs()) do
            if mob:isAlive() then
                names[mob:getName()] = true
            end
        end

        return names
    end

    it('The Voracious Resurgence: shares the menu with Omen', function()
        spawnParty(2, xi.zone.REISENJIMA, 'EarthlyConcres')

        local instance = queueIn('EarthlyConcres', 16, 2, xi.zone.REISENJIMA_HENGE)
        assert(up(instance)['Nii_Aquu'], 'No Nii Aquu')
        clear(instance)
        assert(instance:completed(), 'Not won')
    end)

    describe('Dynamis - Divergence', function()
        local divergence = xi.zone.DYNAMIS_SAN_DORIA_D

        it('takes three or more, and adds time for the first two waves', function()
            spawnParty(3, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints', xi.keyItem.EMPTY_HOURGLASS)

            local instance = queueIn('Enigmatic_Footprints', 3593, 1, divergence)
            assert(instance:getName() == 'divergence', 'Wrong run')
            clear(instance)
            assert(up(instance)['Squadron_Knight'], 'No second wave')
            clear(instance)
            assert(up(instance)['Squadron_Evoker'], 'No third wave')
            assert(instance:getTimeLeft() > 119 * 60 - 60, 'No time added')
            clear(instance)
            assert(instance:completed(), 'Not won')
            party[1].assert.no:hasKI(xi.keyItem.EMPTY_HOURGLASS)
        end)

        it('refuses two', function()
            spawnParty(2, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints', xi.keyItem.EMPTY_HOURGLASS)
            party[1].entities:gotoAndTrigger('Enigmatic_Footprints')
            party[1].events:update(3593, 1)
            party[1].events:finish(3593, 0)
            wait(6)
            party[1].entities:gotoAndTrigger('Enigmatic_Footprints')
            party[1].events:expect({ eventId = 3593 })
        end)

        it('puts strangers in one shared run', function()
            local strangers = {}
            for i = 1, 2 do
                spawnParty(1, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints_#2')
                party[1].entities:gotoAndTrigger('Enigmatic_Footprints_#2')
                party[1].events:update(3636, bit.lshift(1, 16))
                xi.test.world:tick(xi.tick.TIME)
                party[1].events:finish(3636, 2)
                arrive(divergence)
                strangers[i] = party[1]
            end

            local instance = assert(strangers[1]:getInstance())
            assert(instance:getName() == 'divergence_shared', 'Wrong run')
            assert(#instance:getChars() == 2, 'They are not together')
        end)

        it('takes nobody in who only asks how the area is doing', function()
            spawnParty(1, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints_#2')
            party[1].entities:gotoAndTrigger('Enigmatic_Footprints_#2')
            party[1].events:update(3636, bit.lshift(1, 14))
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(3636, 2)
            xi.test.world:tick()
            party[1].assert:inZone(xi.zone.SOUTHERN_SAN_DORIA)
        end)
    end)

    it('Delve: a bead takes a notorious monster out', function()
        spawnParty(2, xi.zone.CEIZAK_BATTLEGROUNDS, 'Veil', xi.keyItem.CELADON_YANTRIC_PLANCHETTE)
        party[1]:setCharVar('DelveBeads', 1)

        local instance = pollIn('Veil', 5501, 821, xi.zone.CIRDAS_CAVERNS_U)
        assert(not up(instance)['Resolute_Leafkin'] and up(instance)['Pustulous_Umbril'], 'Wrong monsters')
        clear(instance)
        assert(up(instance)['Primogenial_Marolith'], 'No boss')
    end)

    describe('Sinister Reign', function()
        it('fights one foe when the leader picks it', function()
            spawnParty(2, xi.zone.RAKAZNAR_INNER_COURT, 'Infernal_Transposer', xi.keyItem.MACABRE_SIMULACRUM)

            local instance = pollIn('Infernal_Transposer', 5517, 866, xi.zone.RALA_WATERWAYS_U)
            assert(up(instance)['Balamor'], 'Wrong foe')
            clear(instance)
            assert(instance:completed(), 'Not won')
        end)

        it('has three waves when it is left to chance', function()
            spawnParty(2, xi.zone.RAKAZNAR_INNER_COURT, 'Infernal_Transposer', xi.keyItem.MACABRE_SIMULACRUM)

            local instance = pollIn('Infernal_Transposer', 5517, 854, xi.zone.RALA_WATERWAYS_U)
            for _ = 1, 3 do
                assert(not instance:completed(), 'Won too early')
                clear(instance)
            end

            assert(instance:completed(), 'Not won')
        end)
    end)

    it('Skirmish: the tier sets the time, and the party moves up a floor', function()
        spawnParty(2, xi.zone.YORCIA_WEALD, 'Augural_Conveyor', xi.keyItem.YORCIA_SIMULACRUM)
        party[1]:setCharVar('SkirmishTier', 3)

        local instance = pollIn('Augural_Conveyor', 5500, 4797224, xi.zone.YORCIA_WEALD_U)
        assert(instance:getTimeLeft() > 34 * 60 and instance:getTimeLeft() <= 35 * 60, 'Wrong time')
        clear(instance)
        assert(up(instance)['Thorny_Rafflesia'], 'No second floor')
        assert(party[2]:getXPos() < 0, 'Not on the second floor')
    end)

    it('Vagary', function()
        spawnParty(2, xi.zone.OUTER_RAKAZNAR, 'Duskbrood_Gate', xi.keyItem.PROTOTYPE_SIGIL_PEARL)

        local instance = pollIn('Duskbrood_Gate', 5516, 803, xi.zone.OUTER_RAKAZNAR_U1)
        assert(up(instance)['Perfidien'], 'No Perfidien')
        party[1].assert.no:hasKI(xi.keyItem.PROTOTYPE_SIGIL_PEARL)
    end)

    it('Incursion: the level goes up with the leader', function()
        spawnParty(2, xi.zone.MARJAMI_RAVINE, 'Weathered_Canvas')
        party[1]:setCharVar('IncursionLevel', 5)

        local instance = pollIn('Weathered_Canvas', 5514, 856, xi.zone.CIRDAS_CAVERNS_U)
        for _, mob in pairs(instance:getMobs()) do
            assert(mob:getMainLvl() >= 124, string.format('Level %d', mob:getMainLvl()))
        end
    end)

    it('Sortie: everything is up at once', function()
        spawnParty(2, xi.zone.KAMIHR_DRIFTS, 'Diaphanous_Transposer', xi.keyItem.SHINY_RAKAZNARIAN_PLATE)

        local names = up(queueIn('Diaphanous_Transposer', 68, 1, xi.zone.OUTER_RAKAZNAR_U1))
        assert(names['Abject_Acuex'] and names['Cachaemic_Ghost'] and names['Abject_Leech'], 'A sector is empty')
    end)

    it('Legion: a second pass for the same hall joins the first', function()
        local instances = {}
        for i = 1, 2 do
            spawnParty(2, xi.zone.ROLANBERRY_FIELDS, 'Legion_Tome')
            party[1]:addItem(xi.item.LEGION_PASS)
            party[1].actions:tradeNpc('Legion_Tome', { xi.item.LEGION_PASS })
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(8009, 0)
            party[2].events:finish(8003, 0)
            instances[i] = arrive(xi.zone.MAQUETTE_ABDHALJS_LEGION_A)
        end

        assert(#instances[1]:getChars() == 4, 'They are not together')

        -- Four of the 36 places are taken.
        local settings = { hall = 1 }
        for _, case in ipairs({ { players = 32, joins = true }, { players = 33, joins = false } }) do
            local stranger = xi.test.world:spawnPlayer({ zone = xi.zone.ROLANBERRY_FIELDS, level = 99 })
            local joined
            stranger:getData().instanceEntry =
            {
                onReady = function(instance)
                    joined = #instance:getChars() == 4
                end,
            }

            stranger:createInstance(xi.zone.MAQUETTE_ABDHALJS_LEGION_A, 'legion', settings, case.players)
            xi.test.world:tick(xi.tick.TIME)
            assert(joined == case.joins, string.format('Wrong for %d', case.players))
        end
    end)

    describe('Moblin Maze Mongers', function()
        local function trade(voucher, runes)
            spawnParty(2, xi.zone.LOWER_JEUNO, 'Maze_Mongers_Shopfront')
            party[1]:addItem({ id = xi.item.MAZE_TABULA_M01, exdata = { voucher = voucher, runes = runes } })
            party[1].actions:tradeNpc('Maze_Mongers_Shopfront', { xi.item.MAZE_TABULA_M01 })
        end

        local function order(runes)
            trade(3, runes)
            party[1].events:update(20001, 0)
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(20001, 4)

            return arrive(xi.zone.GHOYUS_REVERIE)
        end

        it('has the floors of the voucher', function()
            local instance = order({})
            clear(instance)
            clear(instance)
            assert(instance:completed(), 'Not won')
        end)

        it('has more with Trial by Numbers', function()
            local instance = order({ { id = 102, rotation = 0, position = 0 } })
            clear(instance)
            clear(instance)
            assert(not instance:completed(), 'Won too early')
            clear(instance)
            assert(instance:completed(), 'Not won')
        end)

        it('opens nothing without a tabula', function()
            spawnParty(1, xi.zone.LOWER_JEUNO, 'Maze_Mongers_Shopfront')
            party[1].entities:gotoAndTrigger('Maze_Mongers_Shopfront')
            party[1].events:expectNotInEvent()
        end)

        it('opens nothing for a voucher without a maze', function()
            trade(5, {})
            party[1].events:expectNotInEvent()
        end)
    end)

    describe('Master Trials', function()
        local function spawnMasters(size, zoneId, npcName, keyItem)
            spawnParty(size, zoneId, npcName, keyItem)
            for _, player in ipairs(party) do
                player:setMod(xi.mod.SUPERIOR_LEVEL, 5)
            end
        end

        it('Wings of War takes three', function()
            spawnMasters(3, xi.zone.CASTLE_ZVAHL_KEEP, 'Valhallan_Rift', xi.keyItem.WING_OF_WAR)

            local instance = queueIn('Valhallan_Rift', 117, 4, xi.zone.GWORA_THRONE_ROOM)
            local names    = up(instance)
            assert(names['Chaos'] and names['Bahamut'], 'Someone is missing')
            clear(instance)
            assert(instance:completed(), 'Not won')
            party[3].assert.no:hasKI(xi.keyItem.WING_OF_WAR)
        end)

        it('Wings of War refuses two', function()
            spawnMasters(2, xi.zone.CASTLE_ZVAHL_KEEP, 'Valhallan_Rift', xi.keyItem.WING_OF_WAR)
            party[1].entities:gotoAndTrigger('Valhallan_Rift')
            party[1].events:update(117, 4)
            party[1].events:finish(117, 0)
            wait(6)
            party[1].entities:gotoAndTrigger('Valhallan_Rift')
            party[1].events:expect({ eventId = 117 })
        end)

        local pick = bit.lshift(7, 18)

        it('Black and White opens with a trade', function()
            spawnMasters(2, xi.zone.ALZADAAL_UNDERSEA_RUINS, '_20m')
            party[1]:addItem(xi.item.TREATISE_ON_MONOCHROMACY)
            party[1].actions:tradeNpc('_20m', { xi.item.TREATISE_ON_MONOCHROMACY })
            assert(not party[1]:hasItem(xi.item.TREATISE_ON_MONOCHROMACY), 'Kept the treatise')
            party[1].events:update(405, pick)
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(405, 4)

            local instance = arrive(xi.zone.NYZUL_ISLE)
            assert(up(instance)['Alexander'], 'No Alexander')
            clear(instance)
            assert(instance:completed(), 'Not won')
        end)

        it('Black and White gives the treatise back to those who are no job master', function()
            spawnParty(1, xi.zone.ALZADAAL_UNDERSEA_RUINS, '_20m')
            party[1]:addItem(xi.item.TREATISE_ON_MONOCHROMACY)
            party[1].actions:tradeNpc('_20m', { xi.item.TREATISE_ON_MONOCHROMACY })
            party[1].events:expectNotInEvent()
            assert(party[1]:hasItem(xi.item.TREATISE_ON_MONOCHROMACY), 'Took the treatise')
        end)

        it('Black and White gives it back when a member is no job master', function()
            spawnMasters(2, xi.zone.ALZADAAL_UNDERSEA_RUINS, '_20m')
            party[2]:setMod(xi.mod.SUPERIOR_LEVEL, 0)
            party[1]:addItem(xi.item.TREATISE_ON_MONOCHROMACY)
            party[1].actions:tradeNpc('_20m', { xi.item.TREATISE_ON_MONOCHROMACY })
            party[1].events:expectNotInEvent()
            assert(party[1]:hasItem(xi.item.TREATISE_ON_MONOCHROMACY), 'Took the treatise')
        end)

        it('Black and White is not in the menu without a trade', function()
            spawnMasters(1, xi.zone.ALZADAAL_UNDERSEA_RUINS, '_20m')
            party[1]:addKeyItem(xi.keyItem.LIGHTNING_CELL)
            xi.quest.setVar(party[1], xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.WAKING_THE_COLOSSUS, 'Prog', 3)
            party[1].entities:gotoAndTrigger('_20m')
            party[1].events:update(405, pick)
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(405, 4)
            xi.test.world:tick()
            party[1].assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
        end)
    end)

    it('Campaign Ops', function()
        spawnParty(2, xi.zone.VUNKERL_INLET_S, 'Beastman_Ensign')
        party[1].entities:gotoAndTrigger('Beastman_Ensign')
        party[1].events:update(200, 555)
        xi.test.world:tick(xi.tick.TIME)
        party[1].events:finish(200, 4)
        assert(up(arrive(xi.zone.EVERBLOOM_HOLLOW))['Nickel_Quadav'], 'No beastmen')
    end)
end)
