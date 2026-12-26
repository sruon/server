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

    -- A tick takes time too.
    local function wait(seconds)
        local finish = xi.test.world:getSteadyTime() + seconds
        while xi.test.world:getSteadyTime() < finish do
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

    local function find(entities, name)
        for _, entity in pairs(entities) do
            -- Some gates were never captured, so they are nowhere.
            local isPlaced = entity:getXPos() ~= 0 or not string.find(name, 'Gate')
            if entity:getName() == name and isPlaced then
                return entity
            end
        end

        error(string.format('No %s', name))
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

        local function getMobs(instance, name)
            local mobs = {}
            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() == name and mob:isAlive() then
                    table.insert(mobs, mob)
                end
            end

            return mobs
        end

        it('takes three or more, and each boss ends its wave', function()
            spawnParty(3, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints', xi.keyItem.EMPTY_HOURGLASS)

            local instance = queueIn('Enigmatic_Footprints', 3593, 1, divergence)
            assert(instance:getName() == 'divergence', 'Wrong run')
            assert(not up(instance)['Squadron_Knight'], 'A squad without its statue')

            -- Ten minutes for the statues, and the boss has the other twenty.
            for number, statue in ipairs(getMobs(instance, 'Corporal_Tombstone')) do
                if number <= 10 then
                    statue:setHP(0)
                end
            end

            wait(2)
            local minutes = instance:getTimeLeft() / 60
            assert(minutes > 68 and minutes <= 70, string.format('%d minutes', minutes))

            getMobs(instance, 'Overseers_Tombstone')[1]:setHP(0)
            wait(5)
            minutes = instance:getTimeLeft() / 60
            assert(minutes > 88 and minutes <= 90, string.format('%d minutes', minutes))

            getMobs(instance, 'Halphas')[1]:setHP(0)
            wait(5)
            assert(#getMobs(instance, 'Corporal_Tombstone') == 0, 'The wave is still there')
            getMobs(instance, 'Disjoined_Elvaan')[1]:setHP(0)
            wait(2)
            assert(instance:completed(), 'Not won')
            party[1].assert:hasKI(xi.keyItem.EMPTY_HOURGLASS)
        end)

        it('brings up a squad when its statue sees someone', function()
            spawnParty(3, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints', xi.keyItem.EMPTY_HOURGLASS)

            local instance = queueIn('Enigmatic_Footprints', 3593, 1, divergence)
            for statueId, squad in pairs(instance:getData().squads) do
                local statue = GetMobByID(statueId, instance)
                if #squad > 0 and statue:isAlive() then
                    statue:updateEnmity(party[1])
                    wait(2)

                    for _, mobId in ipairs(squad) do
                        assert(GetMobByID(mobId, instance):isAlive(), 'Someone is missing')
                    end

                    return
                end
            end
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
                spawnParty(1, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints_#2', xi.keyItem.EMPTY_HOURGLASS)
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
            spawnParty(1, xi.zone.SOUTHERN_SAN_DORIA, 'Enigmatic_Footprints_#2', xi.keyItem.EMPTY_HOURGLASS)
            party[1].entities:gotoAndTrigger('Enigmatic_Footprints_#2')
            party[1].events:update(3636, bit.lshift(1, 14))
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(3636, 2)
            xi.test.world:tick()
            party[1].assert:inZone(xi.zone.SOUTHERN_SAN_DORIA)
        end)
    end)

    describe('Delve', function()
        local function delveIn()
            spawnParty(3, xi.zone.CEIZAK_BATTLEGROUNDS, 'Veil', xi.keyItem.CELADON_YANTRIC_PLANCHETTE)

            return pollIn('Veil', 5501, 821, xi.zone.CIRDAS_CAVERNS_U)
        end

        local function kill(instance, names)
            for _, mob in pairs(instance:getMobs()) do
                if mob:isAlive() and utils.contains(mob:getName(), names) then
                    mob:setHP(0)
                    wait(2)
                end
            end
        end

        local function isOpen(instance, name)
            for _, npc in pairs(instance:getNpcs()) do
                if npc:getName() == name then
                    return npc:getAnimation() == xi.animation.OPEN_DOOR
                end
            end
        end

        it('opens the way as its monsters fall, and pays more for each', function()
            local instance = delveIn()
            assert(up(instance)['Fugacious_Beetle'] and not up(instance)['Mastop'], 'Wrong monsters')
            assert(isOpen(instance, '_7i1') and not isOpen(instance, '_pi6'), 'Wrong doors')

            kill(instance, { 'Transcendent_Scorpion', 'Unfettered_Twitherym' })
            assert(not isOpen(instance, '_pi6'), 'Open too early')
            kill(instance, { 'Supernal_Chapuli' })
            assert(isOpen(instance, '_pi6') and up(instance)['Mastop'], 'The second area is not open')
            assert(party[2]:getCurrency('mweya_plasm') == 500 + 1000 + 1500, 'Wrong plasm')
            party[2].assert:hasKI(xi.keyItem.IMPURE_CELADON_YGGZI)

            kill(instance, { 'Mastop', 'Taxet' })
            assert(isOpen(instance, '_pi5'), 'The last area is not open')
            kill(instance, { 'Muyingwa' })
            assert(instance:completed(), 'Not won')
            assert(party[2]:getCurrency('mweya_plasm') == 3000 + 3000 + 3750 + 60000, 'Wrong plasm')
            party[2].assert:hasKI(xi.keyItem.DETACHED_STINGER)
        end)

        it('opens the second area by itself after a while, and still wants the first monsters', function()
            local instance = delveIn()
            wait(1)
            xi.test.world:skipTime(15 * 60)
            wait(2)
            assert(isOpen(instance, '_pi6'), 'Not open')

            kill(instance, { 'Mastop', 'Taxet' })
            assert(not isOpen(instance, '_pi5'), 'Open with three of them up')
            kill(instance, { 'Transcendent_Scorpion', 'Unfettered_Twitherym', 'Supernal_Chapuli' })
            assert(isOpen(instance, '_pi5'), 'Not open')
        end)

        it('brings its other monsters back after two minutes', function()
            local instance = delveIn()
            kill(instance, { 'Fugacious_Beetle' })
            assert(not up(instance)['Fugacious_Beetle'], 'Still up')
            assert(party[1]:getCurrency('mweya_plasm') > 0, 'No plasm')

            xi.test.world:skipTime(150)
            xi.test.world:tick(xi.tick.SPAWN)

            assert(up(instance)['Fugacious_Beetle'], 'Not back')
        end)

        it('leaves out the monster a bead stands for', function()
            spawnParty(3, xi.zone.CEIZAK_BATTLEGROUNDS, 'Veil', xi.keyItem.CELADON_YANTRIC_PLANCHETTE)
            party[1]:setCharVar('DelveBeads', bit.lshift(1, 1) + bit.lshift(1, 4))

            local instance = pollIn('Veil', 5501, 821, xi.zone.CIRDAS_CAVERNS_U)
            assert(not up(instance)['Supernal_Chapuli'] and up(instance)['Unfettered_Twitherym'], 'Wrong monsters')
            kill(instance, { 'Transcendent_Scorpion', 'Unfettered_Twitherym' })
            assert(up(instance)['Mastop'] and not up(instance)['Taxet'], 'Wrong monsters')
        end)
    end)

    describe('Sinister Reign', function()
        local function reignIn(option)
            return pollIn('Infernal_Transposer', 5517, option, xi.zone.RALA_WATERWAYS_U)
        end

        local function form()
            spawnParty(2, xi.zone.RAKAZNAR_INNER_COURT, 'Infernal_Transposer', xi.keyItem.MACABRE_SIMULACRUM)
        end

        it('fights the foe the leader picks, and remembers it', function()
            form()
            local instance = reignIn(865)
            assert(up(instance)['Ingrid_Reign'], 'Wrong foe')
            clear(instance)
            assert(instance:completed(), 'Not won')
            assert(party[2]:getCharVar('SinisterReign') == 4, 'Forgotten')
        end)

        it('does not open the second tier before the first is beaten', function()
            form()
            party[1]:setCharVar('SinisterReign', 3)
            party[1].entities:gotoAndTrigger('Infernal_Transposer')
            party[1].events:update(5517, 868)
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(5517, 8)
            wait(4)
            party[1].assert:inZone(xi.zone.RAKAZNAR_INNER_COURT)

            form()
            party[1]:setCharVar('SinisterReign', 7)
            assert(up(reignIn(868))['Teodor'], 'Not open')
        end)

        it('has a foe of each tier when it is left to chance', function()
            form()
            local instance = reignIn(854)
            for _, names in ipairs({ { 'Arciela_Reign', 'Darrcuiln_Reign', 'Ingrid_Reign' }, { 'Morimar_Reign', 'Rosulatia', 'Teodor' }, { 'Arciela_Reign_II', 'Sajjaka', 'August' } }) do
                local found = false
                for _, name in ipairs(names) do
                    found = found or up(instance)[name] == true
                end

                assert(found, string.format('Up: %s', next(up(instance))))
                clear(instance)
                wait(30)
            end

            assert(instance:completed(), 'Not won')
        end)
    end)

    describe('Skirmish', function()
        local function skirmishIn(zoneId, keyItem, rank, clientId, inside)
            spawnParty(2, zoneId, 'Augural_Conveyor', keyItem)
            party[1]:setCharVar('SkirmishRank', rank)

            return pollIn('Augural_Conveyor', 5500, clientId, inside)
        end

        local function defeat(instance, count)
            for _, mob in pairs(instance:getMobs()) do
                if
                    count > 0 and
                    mob:isAlive() and
                    mob:getName() ~= 'Cantonment'
                then
                    mob:setHP(0)
                    count = count - 1
                end
            end

            wait(2)
        end

        it('gives a key at the first goal, and each player a coffer for it', function()
            local instance = skirmishIn(xi.zone.CIRDAS_CAVERNS, xi.keyItem.CIRDAS_SIMULACRUM, 3, 818, xi.zone.CIRDAS_CAVERNS_U)

            defeat(instance, 69)
            assert(not party[1]:hasItem(xi.item.FENESTRAL_KEY, xi.inv.TEMP_ITEMS), 'A key too early')
            defeat(instance, 1)
            assert(party[2]:hasItem(xi.item.FENESTRAL_KEY, xi.inv.TEMP_ITEMS), 'No key')
            assert(not instance:completed(), 'Over without the key')

            local key = assert(party[2]:findItem(xi.item.FENESTRAL_KEY, xi.inv.TEMP_ITEMS))
            party[2].actions:useItem(party[2], key:getSlotID(), xi.inv.TEMP_ITEMS)
            wait(14)
            assert(instance:completed(), 'The key did nothing')
            assert(instance:getTimeLeft() > 330 and instance:getTimeLeft() <= 360, 'Wrong time')

            -- The second coffer is the second player's.
            local coffer = GetNPCByID(zones[xi.zone.CIRDAS_CAVERNS_U].npc.TREASURE_COFFER_OFFSET + 1, instance)
            party[1].entities:gotoAndTrigger(coffer)
            party[1].events:expectNotInEvent()
            party[2].entities:gotoAndTrigger(coffer)
            party[2].events:update(2011, 2)
            assert(party[2]:hasItem(xi.item.GHASTLY_STONE_P1) and not party[2]:hasItem(xi.item.NINZAS), 'Wrong item')
            party[2].events:update(2011, 11)
            assert(party[2]:hasItem(xi.item.NINZAS), 'Not everything')
            party[2].events:finish(2011, 11)
            wait(1)

            party[2].entities:gotoAndTrigger(coffer)
            party[2].events:update(2011, 11)
            assert(party[2]:getItemCount(xi.item.GHASTLY_STONE_P1) == 1, 'Twice')
        end)

        it('counts fragments', function()
            local instance = skirmishIn(xi.zone.OUTER_RAKAZNAR, xi.keyItem.RAKAZNAR_SIMULACRUM, 3, 826, xi.zone.OUTER_RAKAZNAR_U1)
            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() == 'Unwavering_Ironclad' then
                    mob:setHP(0)
                end
            end

            wait(2)
            assert(instance:getData().progress == 12, 'Wrong number')
        end)

        describe('Yorcia', function()
            local function cantonmentIn()
                local instance = skirmishIn(xi.zone.YORCIA_WEALD, xi.keyItem.YORCIA_SIMULACRUM, 1, 808, xi.zone.YORCIA_WEALD_U)

                return instance, GetMobByID(zones[xi.zone.YORCIA_WEALD_U].mob.CANTONMENT, instance)
            end

            it('sends its foes at the Cantonment, and is won by keeping it', function()
                local instance, cantonment = cantonmentIn()
                cantonment:addMod(xi.mod.DMG, -10000)
                wait(40)

                local attackers = {}
                for _, mob in pairs(instance:getMobs()) do
                    if
                        mob:isAlive() and
                        mob:getTarget() and
                        mob:getTarget():getID() == cantonment:getID()
                    then
                        table.insert(attackers, mob:getName())
                    end
                end

                assert(#attackers == 2, table.concat(attackers, ', '))
            end)

            it('is lost with the Cantonment', function()
                local instance, cantonment = cantonmentIn()
                cantonment:setHP(0)
                wait(2)
                assert(instance:failed(), 'Not lost')
            end)
        end)

        it('is not open to another rank', function()
            spawnParty(2, xi.zone.YORCIA_WEALD, 'Augural_Conveyor', xi.keyItem.YORCIA_SIMULACRUM)
            party[1]:setCharVar('SkirmishRank', 2)
            party[1].entities:gotoAndTrigger('Augural_Conveyor')
            party[1].events:expectNotInEvent()
        end)
    end)

    it('Vagary', function()
        spawnParty(2, xi.zone.OUTER_RAKAZNAR, 'Duskbrood_Gate', xi.keyItem.PROTOTYPE_SIGIL_PEARL)

        local instance = pollIn('Duskbrood_Gate', 5516, 803, xi.zone.OUTER_RAKAZNAR_U1)
        assert(up(instance)['Perfidien'], 'No Perfidien')
        party[1].assert.no:hasKI(xi.keyItem.PROTOTYPE_SIGIL_PEARL)
    end)

    describe('Incursion', function()
        local function incursionIn(level)
            spawnParty(3, xi.zone.MARJAMI_RAVINE, 'Weathered_Canvas', xi.keyItem.VELKK_FETISH)
            party[1]:setCharVar('IncursionLevel', level)

            return pollIn('Weathered_Canvas', 5514, 856, xi.zone.CIRDAS_CAVERNS_U)
        end

        it('has two adherents for each boss, and the last boss of its level', function()
            local instance  = incursionIn(6)
            local adherents = 0
            for _, mob in pairs(instance:getMobs()) do
                if
                    mob:isAlive() and
                    string.find(mob:getName(), 'Adherent')
                then
                    adherents = adherents + 1
                end
            end

            assert(adherents == 12, string.format('%d adherents', adherents))
            assert(up(instance)['Gramk-Droog'] and not up(instance)['Brash_Gramk-Droog'], 'Wrong last boss')
        end)

        it('opens the way to a room once the leader has beaten its boss', function()
            local instance    = incursionIn(0)
            local transmitter = GetNPCByID(zones[xi.zone.CIRDAS_CAVERNS_U].npc.RUSTED_TRANSMITTER_OFFSET, instance)

            party[2].entities:gotoAndTrigger(transmitter)
            party[2].events:expectNotInEvent()

            party[3]:setCharVar('IncursionLevel', 1)
            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() == 'Durs-Vike_Deathspell' then
                    mob:setHP(0)
                end
            end

            wait(2)
            party[1].assert:hasKI(xi.keyItem.DURS_VIKES_EARRING)
            assert(party[2]:hasItem(xi.item.DURS_VIKES_GRAND_COFFER), 'No coffer')
            party[3].assert.no:hasKI(xi.keyItem.DURS_VIKES_EARRING)

            -- Ignor-Mnt's room is still shut, whatever the client asks for.
            for option, x in pairs({ [3] = -237, [4] = -139 }) do
                party[2].entities:gotoAndTrigger(transmitter)
                party[2].events:updateWithPosition(10, option, { x = 1, y = 2, z = 3, rot = 0 })
                assert(math.abs(party[2]:getXPos() - x) < 2, string.format('At %d', party[2]:getXPos()))
                party[2].events:finish(10, option)
                wait(1)
            end
        end)
    end)

    describe('Sortie', function()
        local temporary = xi.inv.TEMP_ITEMS

        local function sortieIn()
            spawnParty(2, xi.zone.KAMIHR_DRIFTS, 'Diaphanous_Transposer', xi.keyItem.SHINY_RAKAZNARIAN_PLATE)

            local instance = queueIn('Diaphanous_Transposer', 68, 1, xi.zone.OUTER_RAKAZNAR_U1)
            for _, player in ipairs(party) do
                player:setUnkillable(true)
            end

            return instance
        end

        local function use(instance, name)
            local npc = find(instance:getNpcs(), name)
            party[1].entities:gotoAndTrigger(npc)
            wait(1)

            return npc
        end

        local function isUp(instance, name)
            return find(instance:getNpcs(), name):getStatus() == xi.status.NORMAL
        end

        it('keeps a gate shut without its key, and has the key in a chest', function()
            local instance = sortieIn()
            local locked   = use(instance, 'Locked_Gate_#A')
            assert(locked:getAnimation() == xi.animation.CLOSE_DOOR, 'It opens without a key')
            assert(not isUp(instance, 'Chest_#A1'), 'A chest for nothing')

            use(instance, 'Gate_#A1')
            assert(isUp(instance, 'Chest_#A1'), 'No chest')
            use(instance, 'Chest_#A1')
            assert(party[2]:hasItem(xi.item.RAKAZNAR_KEY_A, temporary), 'No key')
            assert(party[2]:getCurrency('gallimaufry') == 100, 'Wrong gallimaufry')

            locked = use(instance, 'Locked_Gate_#A')
            assert(locked:getAnimation() == xi.animation.OPEN_DOOR, 'The key does nothing')
        end)

        it('counts what falls to magic, and pays by level', function()
            local instance = sortieIn()
            local paid     = 0
            local killed   = 0
            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() == 'Abject_Acuex' and killed < 3 then
                    paid   = paid + 3 * mob:getMainLvl() - 327
                    killed = killed + 1

                    mob:setLocalVar('lastAttackType', xi.attackType.MAGICAL)
                    mob:setHP(0)
                end
            end

            wait(1)
            assert(party[1]:getCurrency('gallimaufry') == paid, 'Wrong gallimaufry')
            assert(isUp(instance, 'Chest_#A3') and not isUp(instance, 'Chest_#A4'), 'Wrong chests')
        end)

        it('wants the six gates of the second sector in order', function()
            local instance = sortieIn()
            for _, number in ipairs({ 1, 2, 4, 1, 2, 3, 4, 5 }) do
                use(instance, string.format('Gate_#B%d', number))
                assert(not isUp(instance, 'Chest_#B1'), 'Too early')
                wait(8)
            end

            use(instance, 'Gate_#B6')
            assert(isUp(instance, 'Chest_#B1'), 'No chest')
        end)

        it('leads to a boss and back with its shard, and nowhere without it', function()
            local instance = sortieIn()
            party[1].entities:gotoAndTrigger(find(instance:getNpcs(), 'Diaphanous_Gadget_#A'))
            party[1].events:expectNotInEvent()

            party[1]:addTempItem(xi.item.RAKAZNAR_SHARD_A)
            party[1].entities:gotoAndTrigger(find(instance:getNpcs(), 'Diaphanous_Gadget_#A'))
            party[1].events:updateWithPosition(1005, 1, { x = 1, y = 2, z = 3, rot = 0 })
            party[1].events:finish(1005, 1)
            wait(1)
            assert(party[1]:getXPos() > 600 and up(instance)['Ghatjot'], 'No boss')

            find(instance:getMobs(), 'Ghatjot'):setHP(0)
            wait(1)
            assert(not party[1]:hasItem(xi.item.RAKAZNAR_SHARD_A, temporary), 'Still has the shard')
            assert(party[2]:hasItem(xi.item.RAKAZNAR_SHARD_E, temporary), 'No shard for the basement')

            party[1].entities:gotoAndTrigger(find(instance:getNpcs(), 'Diaphanous_Gadget'))
            party[1].events:updateWithPosition(1009, 1, { x = 1, y = 2, z = 3, rot = 0 })
            party[1].events:finish(1009, 1)
            assert(party[1]:getXPos() < -890, 'Not back')
        end)

        it('does not take a player to a device whose plate they lack', function()
            local instance = sortieIn()
            party[1].entities:gotoAndTrigger(find(instance:getNpcs(), 'Diaphanous_Device'))
            local x = party[1]:getXPos()
            party[1].events:updateWithPosition(1000, 3, { x = -344, y = -150, z = -20, rot = 0 })
            assert(math.abs(party[1]:getXPos() - x) < 1, 'Moved')
            party[1].events:finish(1000, 0)
        end)
    end)

    describe('Legion', function()
        local function legionIn(hall)
            spawnParty(2, xi.zone.ROLANBERRY_FIELDS, 'Legion_Tome')
            party[1]:addItem(xi.item.LEGION_PASS)
            party[1]:setCharVar('LegionHall', hall)
            party[1].actions:tradeNpc('Legion_Tome', { xi.item.LEGION_PASS })
            xi.test.world:tick(xi.tick.TIME)
            party[1].events:finish(8009, 0)
            party[2].events:finish(8003, 0)

            return arrive(xi.zone.MAQUETTE_ABDHALJS_LEGION_A)
        end

        local function enterHall(instance, number)
            for _, player in ipairs(party) do
                player:setUnkillable(true)
                player.entities:gotoAndTrigger(GetNPCByID(zones[xi.zone.MAQUETTE_ABDHALJS_LEGION_A].npc.ANTECHAMBER_PORTAL, instance))
                player.events:finish(10002, 1)
                player.events:updateWithPosition(10010 + number, 0, { x = 1, y = 2, z = 3, rot = 0 })
                player.events:finish(10010 + number, 1000 + number)
                wait(1)
            end
        end

        it('begins when someone goes through the portal, with a minute between waves', function()
            local instance = legionIn(3)
            assert(party[1]:getZPos() < -200, string.format('At %d', party[1]:getZPos()))
            assert(next(up(instance)) == nil, next(up(instance)))

            enterHall(instance, 2)
            assert(party[2]:getZPos() > -200, 'Not in the hall')
            assert(up(instance)['Soaring_Corse'] and not up(instance)['Soaring_Strigoi'], 'Wrong wave')
            assert(math.abs(instance:getTimeLeft() - 35 * 60) < 30, 'Wrong time')

            for _, mob in pairs(instance:getMobs()) do
                if mob:isAlive() then
                    mob:setHP(0)
                end
            end

            wait(2)
            assert(party[2]:getCurrency('legion_point') == 60, 'No points')
            wait(50)
            assert(next(up(instance)) == nil, next(up(instance)))
            wait(12)
            assert(up(instance)['Soaring_Strigoi'], 'No second wave')
        end)

        it('ends in the antechamber', function()
            local instance = legionIn(4)
            enterHall(instance, 3)
            xi.test.world:skipTime(30 * 60)
            wait(3)
            assert(next(up(instance)) == nil and not instance:failed(), 'It goes on')
            assert(party[1]:getCurrency('legion_point') == 0, 'Points for a wave nobody beat')
            party[1].events:updateWithPosition(10018, 0, { x = 1, y = 2, z = 3, rot = 0 })
            party[1].events:finish(10018, 1008)
            assert(party[1]:getZPos() < -260, 'Not back')
            assert(instance:getTimeLeft() > 280, 'No time left')
        end)

        it('a second pass for the same hall joins the first', function()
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

    it('The Voracious Resurgence: Moglesse Oblige', function()
        spawnParty(2, xi.zone.LA_THEINE_PLATEAU, 'Moogle_Meeting')

        local instance = queueIn('Moogle_Meeting', 228, 1, xi.zone.EVERBLOOM_HOLLOW)
        assert(up(instance)['Spikehelm_Argok'] and up(instance)['Tethys'], 'Nobody is there')
        clear(instance)
        assert(instance:completed(), 'Not won')
    end)

    describe('The Voracious Beast', function()
        local function engage(instance, name)
            local mob = find(instance:getMobs(), name)
            for _, player in ipairs(party) do
                player:setUnkillable(true)
            end

            party[1].entities:moveTo(mob)
            party[1].actions:engage(mob)
            wait(2)

            return mob
        end

        it('Garazu-Horeizu calls the copies a while after someone drew, and only he has to fall', function()
            spawnParty(2, xi.zone.CASTLE_ZVAHL_KEEP, 'Valhallan_Rift')
            local instance = queueIn('Valhallan_Rift', 117, 2, xi.zone.GWORA_THRONE_ROOM)
            wait(100)
            assert(up(instance)['Dazbog'] and not up(instance)['Paragons_Gloam'], 'Nobody drew yet')

            local garazu = engage(instance, 'Garazu-Horeizu')
            garazu:setUnkillable(true)
            wait(80)
            assert(not up(instance)['Paragons_Gloam'], 'Too soon')
            wait(12)
            assert(up(instance)['Paragons_Gloam'], 'No copies')

            garazu:setUnkillable(false)
            garazu:setHP(0)
            wait(2)
            assert(instance:completed(), 'Not won')
        end)

        it('helpers step in front of Black Sanctus, and the circles they leave protect Chaos', function()
            spawnParty(2, xi.zone.CASTLE_ZVAHL_KEEP, 'Valhallan_Rift')
            local instance = queueIn('Valhallan_Rift', 117, 3, xi.zone.GWORA_THRONE_ROOM)
            for _, mob in pairs(instance:getMobs()) do
                if mob:isAlly() then
                    mob:setUnkillable(true)
                end
            end

            local chaos = engage(instance, 'Chaos')
            assert(up(instance)['Medada'] and chaos:getMod(xi.mod.DMG) == 0, 'Wrong beginning')

            chaos:setHP(chaos:getMaxHP() / 5)
            wait(2)
            assert(chaos:getHPP() > 90, 'He did not heal')
            for _, mob in pairs(instance:getMobs()) do
                if mob:isAlive() then
                    mob:setUnkillable(false)
                    mob:setHP(mob:getMaxHP())
                end
            end

            chaos:setUnkillable(true)
            wait(5)
            local circles = {}
            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() == 'Profane_Circle' and mob:isAlive() then
                    table.insert(circles, mob)
                end
            end

            assert(#circles == 2 and not up(instance)['Medada'], string.format('%d circles', #circles))
            assert(chaos:getMod(xi.mod.DMG) < 0, 'He is not protected')
            wait(4)
            assert(up(instance)['Cornelia'], 'Nobody joined')

            for _, circle in ipairs(circles) do
                circle:setHP(0)
            end

            wait(2)
            assert(chaos:getMod(xi.mod.DMG) == 0, 'Still protected')
            chaos:setUnkillable(false)
            chaos:setHP(0)
            wait(2)
            assert(instance:completed(), 'Not won')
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
end)
