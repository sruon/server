-----------------------------------
-- How each of the assaults that came out of the captures and the wikis is won. The older ones are in instance_assaults.lua.
-----------------------------------
local ffi = require('ffi')

local assaultHelper = require('scripts.tests.helpers.assault')
local packetReader  = require('scripts.tests.helpers.packet_reader')
local scriptErrors  = require('scripts.tests.helpers.script_errors')

pcall(ffi.cdef, [[
    typedef struct {
        uint16_t id : 9;
        uint16_t size : 7;
        uint16_t sync;
        uint32_t UniqueNo;
        uint16_t ActIndex;
        uint8_t  Number;
        uint8_t  Mode;
        uint16_t Param;
        uint16_t padding00;
    } GP_CLI_COMMAND_MOTION;
]])

pcall(ffi.cdef, [[
    typedef struct {
        uint16_t id : 9;
        uint16_t size : 7;
        uint16_t sync;
        uint32_t UniqueNo;
        int32_t  para;
        uint16_t ActIndex;
        int8_t   mode;
        uint8_t  unknown00;
        int32_t  para2;
    } GP_CLI_COMMAND_FISHING_2;

    typedef struct {
        uint16_t id : 9;
        uint16_t size : 7;
        uint16_t sync;
        uint32_t UniqueNo;
        uint16_t ActIndex;
        uint16_t ActionID;
        uint32_t ActionBuf[4];
    } GP_CLI_COMMAND_ACTION_FISH;
]])

describe('Assault wins', function()
    after_each(scriptErrors.assertNoneInInstances)

    ---@type CClientEntityPair
    local player
    local instance

    local function enter(name)
        player, instance = assaultHelper.enter(name)
    end

    local function find(name, index)
        return assert(Instance:findAll(instance, name)[index or 1], string.format('No %s', name))
    end

    local function talkTo(name, index)
        player.entities:gotoAndTrigger(find(name, index))
    end

    local function wait(seconds)
        for _ = 1, seconds do
            xi.test.world:skipTime(1)
        end
    end

    local function killAll(pattern)
        local mobs = assaultHelper.findAlive(instance, pattern)
        assert(#mobs > 0, string.format('No %s is up', pattern))
        assaultHelper.killAll(player, instance, mobs)
    end

    -- In front of someone, or behind them with a negative distance.
    local function standBefore(entity, distance)
        local at    = entity:getPos()
        local angle = at.rot / 256 * 2 * math.pi
        player:setPos(at.x + distance * math.cos(angle), at.y, at.z - distance * math.sin(angle), at.rot)
    end

    local function emote(id, target)
        -- The server takes one every few seconds.
        wait(2)

        local packet = ffi.new('GP_CLI_COMMAND_MOTION', { UniqueNo = target:getID(), ActIndex = target:getTargID(), Number = id, Mode = xi.emoteMode.ALL })
        player.packets:send(0x05D, packet, assert(ffi.sizeof(packet)))
    end

    local function assertWon(points)
        assert(instance:completed(), 'Not won')

        local worth = instance:getAssault().points
        if points then
            assert(worth == 0, 'The points are in the YAML')

            local rune = GetNPCByID(zones[player:getZoneID()].npc.RUNE_OF_RELEASE, instance)
            local area = xi.assault.missionToArea[instance:getAssault().mission]
            player.entities:gotoAndTrigger(rune)
            player.events:finish(100, 1)

            local paid = player:getAssaultPoint(area)
            assert(paid == math.floor(points * 1.1 * 1.5), string.format('Paid %d', paid))
        end
    end

    -- Those that are won by killing everyone of a kind.
    local kills =
    {
        shanarha_grass_conservation = 'Coney',
        bloody_rondo                = 'Count_Dracula',
        marids_in_the_mist          = 'Marid',
        the_susanoo_shuffle         = 'Orochi',
        better_than_one             = 'Black_Shuck',
        shooting_down_the_baron     = 'Black_Baron',
        stop_the_bloodshed          = 'Chigoe',
        the_price_is_right          = 'King_Goldemar',
        lamia_no_13                 = 'Lamia_No13',
        bellerophons_bliss          = 'Khimaira_14X',
    }

    for name, pattern in pairs(kills) do
        it(string.format('%s is won with every %s down', name, pattern), function()
            enter(name)
            wait(2)
            killAll(pattern)
            assertWon()
        end)
    end

    -- With nobody doing anything, to run what goes on by itself. An error in a script fails it.
    for _, area in pairs(assaultHelper.areas) do
        for _, name in ipairs(area.names) do
            it(string.format('%s goes on by itself for two minutes', name), function()
                enter(name)
                wait(120)
            end)
        end
    end

    -----------------------------------
    -- Leujaoam Sanctum
    -----------------------------------

    it('orichalcum_survey is won by bringing Mulwahah the ore', function()
        enter('orichalcum_survey')
        talkTo('Mulwahah')
        assert(player:hasItem(xi.item.PICKAXE, xi.inv.TEMP_ITEMS), 'No pickaxe')

        -- The first find is whatever comes first, so this only has to find something.
        local point = find('Mining_Point')
        stub('math.randomInt', function(minimum, maximum)
            return maximum == 100 and minimum == 1 and 50 or minimum
        end)

        for _ = 1, 3 do
            player.entities:gotoAndTrigger(point)
            wait(6)
        end

        if not player:hasItem(xi.item.CHUNK_OF_ORICHALCUM_ORE, xi.inv.TEMP_ITEMS) then
            player:addTempItem(xi.item.CHUNK_OF_ORICHALCUM_ORE)
        end

        assert(not instance:completed(), 'Won before the ore is with Mulwahah')
        talkTo('Mulwahah')
        assertWon()
    end)

    it('counting_sheep is won with the first sheep, which a paid shepherd gets out of the ice', function()
        enter('counting_sheep')
        player:addTempItem(xi.item.IMPERIAL_GOLD_PIECE)
        talkTo('Qiqirn_Shepherd')
        assert(not player:hasItem(xi.item.IMPERIAL_GOLD_PIECE, xi.inv.TEMP_ITEMS), 'The shepherd did not take the gold')

        -- The ice does not hold.
        stub('math.randomInt', function(minimum, maximum)
            return maximum
        end)

        local cage = find('Ice_Cage')
        for _, other in ipairs(Instance:findAll(instance, 'Ice_Cage')) do
            if other:getStatus() == xi.status.NORMAL then
                cage = other
                break
            end
        end

        find('Qiqirn_Shepherd'):setPos(cage:getXPos() + 2, cage:getYPos(), cage:getZPos())
        wait(20)
        assert(cage:getStatus() == xi.status.DISAPPEAR, 'The ice is still there')

        talkTo('Karakul')
        assertWon(500)
    end)

    it('supplies_recovery is won with more supplies than the Immortals', function()
        enter('supplies_recovery')
        talkTo('Kuihlud')
        player.events:finish(104, 0)

        for _, imp in ipairs(assaultHelper.findAlive(instance, 'Imp$')) do
            if not instance:completed() then
                player:claimAndKillMob(imp)
            end
        end

        wait(2)
        assertWon()
    end)

    it('azure_experiments is won after four fights', function()
        enter('azure_experiments')
        for _, event in ipairs({ 105, 107, 108, 109 }) do
            assert(not instance:completed(), 'Won too early')
            talkTo('Nareema')
            player.events:finish(event, 0)
            wait(1)

            for _, mob in ipairs(assaultHelper.findAlive(instance, '.')) do
                player:claimAndKillMob(mob)
            end

            wait(2)
        end

        assertWon()
    end)

    it('imperial_code is won by searching the remains of the last of the three', function()
        enter('imperial_code')
        local remains = GetNPCByID(zones[xi.zone.LEUJAOAM_SANCTUM].npc.REMAINS, instance)

        player:claimAndKillMob(find('Danzo'))
        wait(1)
        player.entities:gotoAndTrigger(remains)
        assert(not instance:completed(), 'Won with the first')

        player:claimAndKillMob(find('Oko'))
        player:claimAndKillMob(find('Saizo'))
        wait(1)
        player.entities:gotoAndTrigger(remains)
        assertWon()
    end)

    describe('red_versus_blue', function()
        before_each(function()
            enter('red_versus_blue')
            talkTo('Shailham')
            wait(65)
        end)

        it('is won with Raubahn down', function()
            player:claimAndKillMob(GetMobByID(zones[xi.zone.LEUJAOAM_SANCTUM].mob.RAUBAHN, instance))
            wait(1)
            assert(instance:completed(), 'Not won')
        end)

        it('is lost with Shailham down', function()
            local shailham = find('Shailham')
            shailham:setUnkillable(false)
            shailham:setHP(0)
            wait(1)
            assert(instance:failed(), 'Not lost')
        end)
    end)

    -----------------------------------
    -- Mamool Ja Training Grounds
    -----------------------------------

    it('sagelord_elimination is won when Molaal Ja is nearly down', function()
        enter('sagelord_elimination')
        local sagelord = find('Sagelord_Molaal_Ja')
        player.entities:moveTo(sagelord)
        player.actions:engage(sagelord)
        sagelord:updateEnmity(player)
        wait(1)

        sagelord:setHP(sagelord:getMaxHP() * 0.7)
        wait(2)
        assert(not instance:completed(), 'Won too early')

        sagelord:setHP(sagelord:getMaxHP() * 0.1)
        wait(8)
        assertWon()
    end)

    it('breaking_morale is won by handing over what the crates held', function()
        enter('breaking_morale')
        for _, trainer in ipairs(assaultHelper.findAlive(instance, 'Mamool_Ja_Trainer')) do
            DespawnMob(trainer:getID(), instance)
        end

        talkTo('Supplies_Crate')
        assert(player:hasItem(xi.item.WILD_RABBIT_TAIL, xi.inv.TEMP_ITEMS), 'The crate is empty')
        talkTo('Quhaaja')
        player.events:finish(105, 0)
        assert(not instance:completed(), 'Won with one crate')

        talkTo('Quhaaja')
        player.events:finish(106, 1)
        assertWon(866)
    end)

    it('breaking_morale throws a player who is seen in the pit', function()
        enter('breaking_morale')
        local trainer = find('Mamool_Ja_Trainer')
        player:addTempItem(xi.item.WILD_RABBIT_TAIL)
        for _ = 1, 10 do
            standBefore(trainer, 3)
            wait(1)
            if player:getLocalVar('isCaught') == 1 then
                break
            end
        end

        wait(4)
        player.events:finish(104, 0)
        assert(not player:hasItem(xi.item.WILD_RABBIT_TAIL, xi.inv.TEMP_ITEMS), 'The supplies are not taken back')
    end)

    it('the_double_agent pays less for each mistake', function()
        enter('the_double_agent')
        local agentId = instance:getData().agent
        local first   = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS].npc.QIQIRN_SPY
        for _, spy in ipairs(Instance:findAll(instance, 'Qiqirn_Spy')) do
            if spy:getID() ~= agentId then
                player.entities:gotoAndTrigger(spy)
                player.events:finish(107 + spy:getID() - first, 1)
                break
            end
        end

        assert(not instance:completed(), 'Won with the wrong one')
        player.entities:gotoAndTrigger(GetNPCByID(agentId, instance))
        player.events:finish(107 + agentId - first, 1)
        assertWon()
    end)

    it('imperial_treasure_retrieval is won with one gem', function()
        enter('imperial_treasure_retrieval')
        talkTo('Coffer')
        talkTo('Zahakahm')
        player.events:finish(134, 0)
        assert(not instance:completed(), 'Won without asking')
        talkTo('Zahakahm')
        player.events:finish(135, 1)
        assertWon(333)
    end)

    it('blitzkrieg is won with two hundred down, and goes on when the gate is opened', function()
        enter('blitzkrieg')
        local data = instance:getData()

        local function fight(untilDown)
            for _ = 1, 40 do
                for _, mob in ipairs(assaultHelper.findAlive(instance, '^Molted_')) do
                    -- They come back too fast for claimAndKillMob().
                    if data.down < untilDown and mob:isAlive() then
                        mob:takeDamage(mob:getHP(), player)
                        wait(1)
                    end
                end

                if data.down >= untilDown then
                    break
                end

                wait(16)
            end

            assert(data.down >= untilDown, string.format('%d down', data.down))
        end

        wait(61)
        fight(199)
        assert(not instance:completed(), 'Won too early')
        wait(17)
        fight(200)
        assert(instance:completed(), 'Not won')

        player:addTempItem(xi.item.MAMOOK_BLACKSCALE_KEY)
        talkTo('_jup')
        assert(data.isFree, 'The gate is still shut')
        wait(30)
        fight(300)
        wait(2)

        for _, mob in ipairs(assaultHelper.findAlive(instance, 'Festive_Firedrake')) do
            player:claimAndKillMob(mob)
        end

        wait(2)
        assert(data.hasWonTwice, 'The firedrake did not come')
        assertWon(1533)
    end)

    it('azure_ailments is won with three ailments', function()
        enter('azure_ailments')
        talkTo('Garjham')
        player.events:finish(136, 0)

        player:addStatusEffect(xi.effect.SLOW, { power = 1000, duration = 300, origin = player })
        player:addStatusEffect(xi.effect.STR_DOWN, { power = 10, duration = 300, origin = player })
        talkTo('Garjham')
        assert(not instance:completed(), 'Won with two')

        player:addStatusEffect(xi.effect.AMNESIA, { power = 1, duration = 300, origin = player })
        talkTo('Garjham')
        assertWon(800)
    end)

    -----------------------------------
    -- Lebros Cavern
    -----------------------------------

    it('lebros_supplies is won with every stormer full', function()
        enter('lebros_supplies')
        talkTo('Yazuhma')
        wait(4)
        player:delContainerItems(xi.inv.TEMP_ITEMS)

        for index = 1, #Instance:findAll(instance, 'Imperial_Stormer') do
            if instance:completed() then
                break
            end

            player:addTempItem(xi.item.SEAFOOD_STEWPOT)
            talkTo('Imperial_Stormer', index)
        end

        assertWon()
    end)

    it('evade_and_escape is won with all switches on', function()
        enter('evade_and_escape')
        local count = #Instance:findAll(instance, 'Switch')
        for index = 1, count do
            assert(not instance:completed(), 'Won too early')
            talkTo('Switch', index)
        end

        assertWon()
    end)

    it('siegemaster_assassination is won with Borgerlur down', function()
        enter('siegemaster_assassination')
        local borgerlur = instance:getData().borgerlur
        for _, troll in ipairs(Instance:findAll(instance, 'Old_Troll')) do
            if troll:getID() ~= borgerlur then
                player:claimAndKillMob(troll)
                break
            end
        end

        wait(1)
        assert(not instance:completed(), 'Won with another')
        player:claimAndKillMob(GetMobByID(borgerlur, instance))
        wait(1)
        assertWon()
    end)

    it('apkallu_breeding is won with one couple', function()
        local first = zones[xi.zone.LEBROS_CAVERN].npc.LEBROS_APKALLU
        enter('apkallu_breeding')

        local male   = GetNPCByID(first, instance)
        local female = GetNPCByID(first + 8, instance)
        player.entities:gotoAndTrigger(male)
        player.events:finish(103, 1)
        player:setPos(female:getXPos(), female:getYPos(), female:getZPos())
        male:setPos(female:getXPos() + 2, female:getYPos(), female:getZPos())
        player.entities:gotoAndTrigger(female)
        player.events:finish(104, 1)
        assert(instance:getData().count == 1, 'They are no match')

        talkTo('Rhap_Nelhah')
        player.events:finish(105, 1)
        assertWon(500)
    end)

    it('egg_conservation is won with fifteen hunters down', function()
        enter('egg_conservation')
        for _ = 1, 400 do
            if instance:completed() then
                break
            end

            for _, hunter in ipairs(assaultHelper.findAlive(instance, 'Qiqirn_Eggler')) do
                player:claimAndKillMob(hunter)
            end

            wait(1)
        end

        assert(instance:getData().down == 15, string.format('%d down', instance:getData().down))
        assertWon(1333)
    end)

    describe('operation_black_pearl', function()
        it('is won with Jorporbor down', function()
            enter('operation_black_pearl')
            talkTo('Whyjham')

            for _ = 1, 10 do
                local troll = assaultHelper.findAlive(instance, 'Troll_Combatant')[1]
                local boss  = assaultHelper.findAlive(instance, 'Jorporbor')[1]
                if boss then
                    player:claimAndKillMob(boss)
                    break
                end

                player:claimAndKillMob(assert(troll, 'Nobody comes'))
                wait(1)
            end

            wait(1)
            assertWon(1400)
        end)

        it('is lost when Kadjaya is hit', function()
            enter('operation_black_pearl')
            find('Kadjaya'):takeDamage(1, player, xi.attackType.PHYSICAL, xi.damageType.SLASHING)
            wait(1)
            assert(instance:failed(), 'Not lost')
        end)
    end)

    -----------------------------------
    -- Periqia
    -----------------------------------

    it('saving_private_ryaaf is won with all three found', function()
        enter('saving_private_ryaaf')
        talkTo('Ryaaf')
        talkTo('Balarahb')
        assert(not instance:completed(), 'Won with two')
        talkTo('Rhagmakah')
        assertWon()
    end)

    it('building_bridges is won with four switches, and a lamia sends players back', function()
        enter('building_bridges')
        local lamia = GetNPCByID(instance:getData().lamiae[1], instance)
        for _ = 1, 10 do
            standBefore(lamia, 3)
            wait(1)
            if player:getLocalVar('isCaught') == 1 then
                break
            end
        end

        player.events:finish(103, 0)

        for index = 1, 4 do
            assert(not instance:completed(), 'Won too early')
            talkTo('Bridge_Switch', index)
        end

        assertWon()
    end)

    it('defuse_the_threat pays for each mine', function()
        enter('defuse_the_threat')
        local mines = {}
        for mineId in pairs(instance:getData().mines) do
            table.insert(mines, mineId)
        end

        for index, mineId in ipairs(mines) do
            local mine = GetNPCByID(mineId, instance)
            if index <= 2 then
                player:setPos(mine:getXPos(), mine:getYPos(), mine:getZPos())
                wait(1)
                player.entities:gotoAndTrigger(mine)
            elseif instance:getData().mines[mineId] then
                player:setPos(mine:getXPos() + 12, mine:getYPos(), mine:getZPos())
                wait(36)
            end
        end

        wait(1)
        assert(instance:getData().defused == 2, string.format('%d defused', instance:getData().defused))
        assertWon(733)
    end)

    it('operation_snake_eyes is won with Lamia No.17 down', function()
        enter('operation_snake_eyes')
        killAll('Qutrub')
        player:claimAndKillMob(find('Merrow_No16'))
        player:claimAndKillMob(find('Lamia_No14'))
        wait(2)

        local umarid = find('Umarid')
        umarid:setHP(umarid:getMaxHP() * 0.4)
        wait(2)
        player:claimAndKillMob(find('Lamia_No17'))
        wait(1)
        assert(umarid:isAlly(), 'General Umarid is still charmed')
        assertWon()
    end)

    it('wake_the_puppet is won with four Mark-IIs shut down next to Adeeha', function()
        enter('wake_the_puppet')
        local adeeha = find('Adeeha')

        for _, name in ipairs({ 'Maymun_33', 'Maymun_09', 'Maymun_21', 'Maymun_27' }) do
            assert(not instance:completed(), 'Won too early')

            local puppet = find(name)
            player.entities:moveTo(puppet)
            emote(xi.emote.SALUTE, puppet)

            for _, wight in ipairs(assaultHelper.findAlive(instance, 'Wight')) do
                DespawnMob(wight:getID(), instance)
            end

            puppet:setPos(adeeha:getXPos() + 2, adeeha:getYPos(), adeeha:getZPos())
            player.entities:moveTo(adeeha)
            emote(xi.emote.GOODBYE, puppet)
        end

        assertWon(1000)
    end)

    -----------------------------------
    -- Ilrusi Atoll
    -----------------------------------

    it('lamia_no_13 has soldiers who change sides when they are dispelled', function()
        enter('lamia_no_13')
        local soldier = find('Fallen_Volunteer')
        assert(not soldier:isAlly(), 'He is on our side already')

        soldier:triggerListener('MAGIC_TAKE', soldier, player, GetSpell(xi.magic.spell.DISPEL))
        wait(2)
        assert(soldier:isAlly(), 'He is still charmed')
        assert(soldier:isEngaged(), 'He does not fight')
    end)

    it('demolition_duty is won with five wrecks down', function()
        enter('demolition_duty')
        wait(1)
        talkTo('Uzhahn')
        wait(2)
        assert(find('Demolition_Automaton'):isAlive(), 'No automaton')

        local wrecks = Instance:findAll(instance, 'Wreckage')
        assert(#wrecks == 5, string.format('%d wrecks', #wrecks))

        -- It goes to work on its own.
        local automaton = find('Demolition_Automaton')
        player.entities:moveTo(wrecks[1])
        automaton:setPos(wrecks[1]:getXPos() + 3, wrecks[1]:getYPos(), wrecks[1]:getZPos())
        wait(3)
        assert(automaton:isEngaged(), 'It does nothing')

        for _, wreck in ipairs(wrecks) do
            player:claimAndKillMob(wreck)
        end

        wait(1)
        assert(find('_jj4'):getAnimation() == xi.animation.OPEN_DOOR, 'The way is still shut')
        assert(not instance:completed(), 'Won before Uzhahn knows')
        talkTo('Uzhahn')
        assertWon()
    end)

    it('searat_salvation pays for each diver who gets to the chief', function()
        enter('searat_salvation')
        local chief = find('Qiqirn_Chief_Diver')
        for index = 1, 2 do
            talkTo('Qiqirn_Diver', index)
            find('Qiqirn_Diver', index):setPos(chief:getXPos() + 3, chief:getYPos(), chief:getZPos())
        end

        wait(1)
        assert(instance:getData().arrived == 2, string.format('%d arrived', instance:getData().arrived))
        talkTo('Qiqirn_Chief_Diver')
        assertWon(666)
    end)

    it('apkallu_seizure is won with a friendly player and a hamsi', function()
        enter('apkallu_seizure')
        local apkallu   = find('Fairy_Apkallu')
        local professor = find('Clavauert_B_Chanoix')

        player:addTempItem(xi.item.HAMSI)
        standBefore(apkallu, 3)
        wait(1)
        emote(xi.emote.BOW, apkallu)
        emote(xi.emote.WAVE, apkallu)

        standBefore(apkallu, -2)
        player.actions:trigger(apkallu)
        assert(not player:hasItem(xi.item.HAMSI, xi.inv.TEMP_ITEMS), 'It did not take the hamsi')

        apkallu:setPos(professor:getXPos() + 2, professor:getYPos(), professor:getZPos())
        wait(1)
        assertWon(666)
    end)

    it('lost_and_found is won with the ring', function()
        enter('lost_and_found')
        talkTo('Tian_Tian')

        local data = instance:getData()
        for spotId, spotFind in pairs(data.spots) do
            if spotFind == 'CLUE' then
                local spot = GetNPCByID(spotId, instance)
                player:setPos(spot:getXPos(), spot:getYPos(), spot:getZPos())
                wait(1)
                player.actions:trigger(spot)
                break
            end
        end

        assert(data.clues == 1, 'No clue')
        talkTo('Tian_Tian')
        wait(5)

        local ring = GetNPCByID(data.ring, instance)
        player:setPos(ring:getXPos(), ring:getYPos(), ring:getZPos())
        wait(1)
        player.actions:trigger(ring)
        assertWon()
    end)

    it('deserter pays more for the disarmed than for the dead', function()
        enter('deserter')
        wait(1)
        local agents = assaultHelper.findAlive(instance, 'LAMIA$')
        player:claimAndKillMob(agents[1])

        stub('math.randomInt', function(minimum, maximum)
            return minimum
        end)

        agents[2]:triggerListener('CRITICAL_TAKE', agents[2])
        wait(1)
        assert(agents[2]:isAlly(), 'He still fights')

        talkTo('Raubahn')
        player.events:finish(103, 1)
        assertWon(133)
    end)

    it('desperately_seeking_cephalopods is won with what the orobon ate', function()
        local ID = zones[xi.zone.ILRUSI_ATOLL]
        enter('desperately_seeking_cephalopods')
        talkTo('Ulbuun')
        player.events:finish(104, 0)

        -- It is on the line of whoever fishes near the right fisher.
        xi.test.world:setSetting('map.FISHING_ENABLE', true)
        player:setSkillLevel(xi.skill.FISHING, 1000)
        player:addItem(xi.item.EBISU_FISHING_ROD)
        player:addItem(xi.item.SINKING_MINNOW)
        player:equipItem(xi.item.EBISU_FISHING_ROD, nil, xi.slot.RANGED)
        player:equipItem(xi.item.SINKING_MINNOW, nil, xi.slot.AMMO)
        player.entities:moveTo(find(instance:getData().lucky))

        local orobon  = GetMobByID(ID.mob.FISHED_OFFSET + 5, instance)
        local fishing = { cast = 0x0E, check = 2, reelIn = 3, release = 4 }
        for _ = 1, 40 do
            local cast = ffi.new('GP_CLI_COMMAND_ACTION_FISH', { UniqueNo = player:getID(), ActIndex = player:getTargID(), ActionID = fishing.cast })
            player.packets:send(0x01A, cast, assert(ffi.sizeof(cast)))
            xi.test.world:skipToNextVanaDay()
            player.packets:clear()

            local check = ffi.new('GP_CLI_COMMAND_FISHING_2', { UniqueNo = player:getID(), ActIndex = player:getTargID(), mode = fishing.check })
            player.packets:send(0x110, check, assert(ffi.sizeof(check)))

            local special = 0
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x115 then
                    special = packetReader.readU32(packet.data, 0x14)
                end
            end

            wait(1)
            local reelIn = ffi.new('GP_CLI_COMMAND_FISHING_2', { UniqueNo = player:getID(), ActIndex = player:getTargID(), mode = fishing.reelIn, para2 = special })
            player.packets:send(0x110, reelIn, assert(ffi.sizeof(reelIn)))
            wait(1)

            local release = ffi.new('GP_CLI_COMMAND_FISHING_2', { UniqueNo = player:getID(), ActIndex = player:getTargID(), mode = fishing.release })
            player.packets:send(0x110, release, assert(ffi.sizeof(release)))
            wait(5)

            if orobon:isAlive() then
                break
            end

            for _, mobId in ipairs({ 0, 1, 2, 3, 4 }) do
                local mob = GetMobByID(ID.mob.FISHED_OFFSET + mobId, instance)
                if mob:isAlive() then
                    player:claimAndKillMob(mob)
                end
            end

            player:setAnimation(xi.animation.NONE)
            if not player:hasItem(xi.item.SINKING_MINNOW) then
                player:addItem(xi.item.SINKING_MINNOW)
                player:equipItem(xi.item.SINKING_MINNOW, nil, xi.slot.AMMO)
            end
        end

        assert(orobon:isAlive(), 'The orobon did not bite')
        player:claimAndKillMob(orobon)
        wait(1)
        assert(player:hasItem(xi.item.AHTAPOT, xi.inv.TEMP_ITEMS), 'It ate nothing')

        talkTo('Ulbuun')
        assertWon()
    end)
end)
