-----------------------------------
-- Entrances, warps, groups and settings, through Omen, Odyssey, Meeble Burrows and Ambuscade.
-- Their fights are placeholders, so these only cover getting in, moving around and getting out.
-----------------------------------
local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('Instances with floors or settings', function()
    after_each(scriptErrors.assertNoneInInstances)

    ---@type CClientEntityPair
    local leader
    ---@type CClientEntityPair
    local member

    local function spawnParty(zoneId, keyItem, npcName)
        local players = {}
        for i = 1, 2 do
            players[i] = xi.test.world:spawnPlayer({ zone = zoneId, job = xi.job.WAR, level = 99 })
            players[i]:addKeyItem(keyItem)
            players[i].entities:moveTo(npcName)
        end

        leader, member = players[1], players[2]
        leader.actions:inviteToParty(member)
        member.actions:acceptPartyInvite()
    end

    -- A tick takes time too.
    local function wait(seconds)
        local finish = xi.test.world:getSteadyTime() + seconds
        while xi.test.world:getSteadyTime() < finish do
            xi.test.world:skipTime(1)
        end
    end

    -- Applies at a queue entrance and walks in once it is ready.
    local function queueIn(npcName, events, option, zoneId)
        leader.entities:gotoAndTrigger(npcName)
        leader.events:update(events.apply, option)
        leader.events:finish(events.apply, 0)
        wait(6)
        leader.entities:gotoAndTrigger(npcName)
        leader.events:update(events.enter, 1)
        xi.test.world:tick(xi.tick.TIME)
        leader.events:finish(events.enter, 2)
        member.events:finish(events.member, 0)
        xi.test.world:tick()
        wait(4)
        leader.assert:inZone(zoneId)
        member.assert:inZone(zoneId)

        return assert(leader:getInstance())
    end

    local function isAt(player, x, z)
        return math.abs(player:getXPos() - x) < 1 and math.abs(player:getZPos() - z) < 1
    end

    local function killAll(instance)
        for _, mob in pairs(instance:getMobs()) do
            if mob:isAlive() then
                leader:claimAndKillMob(mob)
            end
        end

        wait(2)
    end

    local function findUp(instance, pattern)
        local found = {}
        for _, mob in pairs(instance:getMobs()) do
            if mob:isAlive() and string.find(mob:getName(), pattern) then
                table.insert(found, mob)
            end
        end

        return found
    end

    local function countUp(instance, name)
        local count = 0
        for _, mob in pairs(instance:getMobs()) do
            if mob:isAlive() then
                assert(mob:getName() == name, string.format('%s is up', mob:getName()))
                count = count + 1
            end
        end

        return count
    end

    local function leaveWith(player, item, zoneId)
        player.actions:useItem(player, assert(player:findItem(item, xi.inv.TEMP_ITEMS)):getSlotID(), xi.inv.TEMP_ITEMS)
        wait(14)
        player.events:finish(10000, 0)
        xi.test.world:tick()
        player.assert:inZone(zoneId)
    end

    it('finds mistakes in the steps of a script', function()
        local groups = { bats = true, bees = true }
        local warps  = { hive = true }

        local right =
        {
            { name = 'bats', count = 2, exits = { [1] = 'hive', [2] = { 'hive', 'last' } } },
            { name = 'hive', groups = { 'bees' }, warp = 'hive' },
            { name = 'last', groups = {}, exits = {} },
        }

        local wrong =
        {
            { { groups = { 'bats' } } },
            { { name = 'bats' }, { name = 'bats' } },
            { { name = 'wasps' } },
            { { name = 'bats', groups = { 'wasps' } } },
            { { name = 'bats', warp = 'cave' } },
            { { name = 'bats', groups = {} } },
            { { name = 'bats', exits = { [1] = 'bees' } } },
        }

        local content = Instance:new()
        assert(content:findMistake(groups, warps) == nil, 'No steps')

        content.steps = right
        assert(content:findMistake(groups, warps) == nil, 'Right steps')

        for number, steps in ipairs(wrong) do
            content.steps = steps
            assert(content:findMistake(groups, warps), string.format('Mistake %d', number))
        end

        -- A class can have warps in fields of its own.
        content.steps      = { { name = 'bats', light = 'cave' } }
        assert(content:findMistake(groups, warps) == nil, 'It is not said to be a warp')
        content.warpFields = { 'light' }
        assert(content:findMistake(groups, warps), 'There is no such light')

        assert(InstanceAssault:new():findMistake(groups, warps), 'An assault without its block')
    end)

    describe('Classes', function()
        local order
        local class
        local content

        before_each(function()
            order   = {}
            class   = Instance:extend()
            content = class:new()

            function class:onProgress(instance, progress)
                table.insert(order, 'class')
            end

            function content:onProgress(instance, progress)
                table.insert(order, 'script')
                return progress
            end
        end)

        it('run the hook of the class, then the one of the script', function()
            assert(content:run('onProgress', nil, 5) == 5, 'Wrong result')
            assert(table.concat(order, ' ') == 'class script', 'Wrong order')
        end)

        it('do not let a script run the hook of its class again', function()
            content = class:new()

            function content:onProgress(instance, progress)
                class.onProgress(self, instance, progress)
            end

            local worked, problem = pcall(content.run, content, 'onProgress', nil, 5)
            assert(not worked and string.find(problem, 'onProgress runs by itself'), 'It ran')
            assert(table.concat(order, ' ') == 'class', 'It ran twice')

            -- Nothing is left open for the next call.
            assert(not pcall(class.onProgress, content, nil, 5), 'It ran on its own')

            worked, problem = pcall(Instance.onWipe, content, nil)
            assert(not worked and string.find(problem, 'onWipe runs by itself'), 'The one of Instance ran')
        end)

        it('hand events to the zone when no level has a hook for them', function()
            assert(content:getHandler('onEventFinish') == nil, 'There is none')
            assert(class:new():getHandler('onProgress')(nil, 5) == nil and order[1] == 'class', 'The class has one')
        end)

        it('need every level to say yes', function()
            function class:canJoin(player)
                return player == 'member'
            end

            function content:canJoin(player)
                return true
            end

            assert(content:allows('canJoin', 'member'), 'Both say yes')
            assert(not content:allows('canJoin', 'stranger'), 'The script let in who the class did not')
        end)
    end)

    describe('Omen', function()
        local henge = xi.zone.REISENJIMA_HENGE

        -- Which of the objectives the floors get.
        local objective =
        {
            TRANSCENDED = 1,
            SWEETWATER  = 2,
            SPECIFIC    = 3,
            ALL         = 4,
            NONE        = 5,
        }

        local function enter(number)
            stub('utils.randomEntry', function(list)
                return list[number or objective.ALL] or list[1]
            end)

            spawnParty(xi.zone.REISENJIMA, xi.keyItem.MYSTICAL_CANTEEN, 'EarthlyConcres')

            return queueIn('EarthlyConcres', { apply = 16, enter = 20, member = 17 }, 1, henge)
        end

        local function pick(instance, light)
            local ingress = assert(GetNPCByID(zones[henge].npc.ETHEREAL_INGRESS, instance))
            leader:setPos(ingress:getXPos(), ingress:getYPos(), ingress:getZPos())
            leader.actions:trigger(ingress)
            leader.events:finish(1000, light)
        end

        -- The client claims to land somewhere else.
        local function land()
            for _, player in ipairs({ leader, member }) do
                player.events:updateWithPosition(1001, 1, { x = 1, y = 2, z = 3, rot = 0 })
                player.events:finish(1001, 1)
            end
        end

        it('goes floor by floor up to the boss, and adds time on the way', function()
            local instance = enter()
            leader.assert.no:hasKI(xi.keyItem.MYSTICAL_CANTEEN)
            assert(#findUp(instance, '^Sweetwater') == 14 and #findUp(instance, '^Transcended') == 2, 'Wrong first floor')
            assert(instance:getTimeLeft() <= 600, 'Too much time')

            killAll(instance)
            pick(instance, 1)
            land()
            assert(isAt(leader, -1116, -838) and isAt(member, -1116, -838), 'Not on the second floor')
            assert(instance:getTimeLeft() > 1100, 'No time added')
            assert(#findUp(instance, 'Beetle') == 8 and #findUp(instance, 'Leech') == 8, 'Wrong second floor')

            killAll(instance)
            pick(instance, 1)
            land()
            assert(countUp(instance, 'Glassy_Craver') == 1, 'No midboss')

            killAll(instance)
            pick(instance, 6)
            land()
            assert(#findUp(instance, '^Sweetwater') == 28 and #findUp(instance, '^Transcended') == 4, 'Wrong path')

            killAll(instance)
            pick(instance, 1)
            land()
            assert(countUp(instance, 'Kyou') == 1, 'No boss')

            killAll(instance)
            assert(instance:completed(), 'Not won')
            leader.assert:hasKI(xi.keyItem.KYOUS_BEAD)
            member.assert:hasKI(xi.keyItem.KYOUS_BEAD)

            pick(instance, 9)
            leader.events:finish(10000, 0)
            xi.test.world:tick()
            leader.assert:inZone(xi.zone.REISENJIMA)
            member.assert:inZone(henge)
        end)

        it('refuses a light the floor does not have', function()
            local instance = enter()

            killAll(instance)
            pick(instance, 10)
            assert(instance:getStage() == 1, 'Moved to the smaller light')
            pick(instance, 6)
            assert(instance:getStage() == 1, 'Moved to a boss path')
        end)

        local function hasLight(instance)
            return assert(GetNPCByID(zones[henge].npc.ETHEREAL_INGRESS, instance)):getStatus() == xi.status.NORMAL
        end

        local function kill(mobs, count)
            for index = 1, count do
                leader:claimAndKillMob(mobs[index])
            end

            wait(2)
        end

        it('wants every transcended foe', function()
            local instance    = enter(objective.TRANSCENDED)
            local transcended = findUp(instance, '^Transcended')
            kill(findUp(instance, '^Sweetwater'), 12)
            kill(transcended, 1)
            assert(not hasLight(instance), 'One is left')
            kill({ transcended[2] }, 1)
            assert(hasLight(instance), 'No light')
        end)

        it('wants a number of sweetwater foes, whatever else is up', function()
            local instance = enter(objective.SWEETWATER)
            local wanted   = instance:getData().objective.number
            assert(wanted >= 7 and wanted <= 14, 'Wrong number')

            kill(findUp(instance, '^Transcended'), 2)
            kill(findUp(instance, '^Sweetwater'), wanted - 1)
            assert(not hasLight(instance), 'One is missing')
            kill(findUp(instance, '^Sweetwater'), 1)
            assert(hasLight(instance), 'No light')
            assert(#findUp(instance, '^Sweetwater') == 14 - wanted, 'The others are gone')
        end)

        it('wants one specific monster', function()
            local instance = enter(objective.SPECIFIC)
            local wanted   = Instance:getStepMobs(instance)[objective.SPECIFIC]
            local others   = {}
            for _, mob in ipairs(findUp(instance, '')) do
                if mob:getID() ~= wanted then
                    table.insert(others, mob)
                end
            end

            kill(others, 5)
            assert(not hasLight(instance), 'The wrong ones did')
            kill({ GetMobByID(wanted, instance) }, 1)
            assert(hasLight(instance), 'No light')
        end)

        it('wants every monster', function()
            local instance = enter(objective.ALL)
            kill(findUp(instance, ''), 15)
            assert(not hasLight(instance), 'One is left')
            kill(findUp(instance, ''), 1)
            assert(hasLight(instance), 'No light')
        end)

        it('can want nothing', function()
            local instance = enter(objective.NONE)
            assert(hasLight(instance), 'No light')
            pick(instance, 1)
            land()
            assert(instance:getStage() == 2, 'Not on the second floor')
            assert(#findUp(instance, 'Tiger') == 0, 'The first floor is still up')
        end)

        it('leads through the smaller light to all of its families', function()
            local instance = enter()
            killAll(instance)
            pick(instance, 1)
            land()
            killAll(instance)
            pick(instance, 10)
            land()
            assert(#findUp(instance, '^Sweetwater') == 56 and #findUp(instance, '^Transcended') == 8, 'Wrong floor')
        end)

        it('gives a card for every hundred merits, for the job they are here with', function()
            local instance = enter()
            leader:setCharVar('OmenMerit', 60)
            killAll(instance)
            assert(leader:hasItem(xi.item.PARAGON_WARRIOR_CARD), 'No card')
            assert(leader:getCharVar('OmenMerit') < 60, 'It was free')
            assert(not member:hasItem(xi.item.PARAGON_WARRIOR_CARD), 'The other one had not earned it')
        end)

        describe('Charges', function()
            -- Their places in the list.
            local kind = { FOE = 3, SPELL = 4, ABILITY = 5, PHYSICAL = 6, ELEMENTAL = 7, WEAPON_SKILL = 8, SKILL_DAMAGE = 11, MAGIC_DAMAGE = 12, CURE = 14 }

            local function enterWith(...)
                local wanted = { ... }
                stub('utils.shuffle', function()
                    return wanted
                end)

                local instance = enter(objective.TRANSCENDED)
                for _, player in ipairs({ leader, member }) do
                    player:setUnkillable(true)
                end

                return instance
            end

            local function engage(instance)
                local mob = findUp(instance, '^Transcended')[1]
                leader:setMod(xi.mod.SPELLINTERRUPT, 100)
                leader.entities:moveTo(mob)
                mob:updateEnmity(leader)
                wait(2)

                return mob
            end

            local function getOpen(instance)
                local open = {}
                for _, charge in ipairs(instance:getData().charges.open) do
                    open[charge.kind.name] = charge
                end

                return open
            end

            it('come up with the first fight, for as many players as there are', function()
                local instance = enterWith(kind.CURE, kind.WEAPON_SKILL, kind.SPELL)
                wait(5)
                assert(next(getOpen(instance)) == nil, 'Nobody fights yet')

                engage(instance)
                local open = getOpen(instance)
                assert(open.spell.target == 6 and open.weaponSkill.target == 10 and open.cure.target == 10, 'Wrong targets')
                assert(open.spell.number == 1 and open.weaponSkill.number == 2 and open.cure.number == 3, 'Wrong order')
            end)

            it('count what falls, and are worth a little', function()
                local instance = enterWith(kind.FOE)
                engage(instance)
                kill(findUp(instance, '^Sweetwater'), 1)
                assert(getOpen(instance).foe.done == 1, 'Not counted')
                kill(findUp(instance, '^Sweetwater'), 1)
                assert(getOpen(instance).foe == nil, 'Not done')
                assert(leader:getCharVar('OmenMerit') == 5 and member:getCharVar('OmenMerit') == 5, 'Not rewarded')
            end)

            it('count weapon skills by their kind, and keep the hardest hit', function()
                local instance = enterWith(kind.PHYSICAL, kind.ELEMENTAL, kind.WEAPON_SKILL, kind.SKILL_DAMAGE)
                instance:getData().charges.amount = 4
                stub('xi.combat.physicalHitRate.getPhysicalHitRate', 1)
                leader:addItem(xi.item.ASH_CLUB)
                leader:equipItem(xi.item.ASH_CLUB, nil, xi.slot.MAIN)
                leader:setSkillLevel(xi.skill.CLUB, 1750)
                local mob = engage(instance)

                leader:setTP(3000)
                leader.actions:engage(mob)
                leader.actions:useWeaponskill(mob, xi.weaponskill.TRUE_STRIKE)
                wait(3)

                local open = getOpen(instance)
                assert(open.weaponSkill.done == 1 and open.physicalSkill.done == 1 and open.elementalSkill.done == 0, 'Wrong count')
                assert(open.skillDamage.done > 0 and open.skillDamage.done < 30000, 'No damage')
            end)

            it('count spells once, and the damage of those that do not burst', function()
                local instance = enterWith(kind.SPELL, kind.MAGIC_DAMAGE, kind.CURE)
                leader:changeJob(xi.job.BLM)
                leader:setLevel(99)
                leader:addSpell(xi.magic.spell.FIRE)
                leader:setMod(xi.mod.MACC, 3000)
                local mob = engage(instance)

                leader:setMP(999)
                leader.actions:useSpell(mob, xi.magic.spell.FIRE)
                wait(8)

                local open = getOpen(instance)
                assert(open.spell.done == 1, 'Wrong count')
                assert(open.magicDamage.done > 0, 'No damage')
                assert(open.cure.done == 0, 'Nobody was healed')
            end)

            it('are over when their time is up', function()
                local instance = enterWith(kind.FOE)
                engage(instance)
                wait(170)
                assert(getOpen(instance).foe, 'Too soon')
                wait(12)
                assert(getOpen(instance).foe == nil, 'Too late')
                kill(findUp(instance, '^Sweetwater'), 2)
                assert(leader:getCharVar('OmenMerit') == 0, 'It still counted')
            end)
        end)
    end)

    describe('Odyssey: Sheol A', function()
        local echoes = xi.zone.WALK_OF_ECHOES_P1

        local function enter()
            spawnParty(xi.zone.RABAO, xi.keyItem.MOGLOPHONE, 'Veridical_Conflux')

            return queueIn('Veridical_Conflux', { apply = 172, enter = 176, member = 173 }, 1, echoes)
        end

        local function find(instance, name)
            for _, npc in pairs(instance:getNpcs()) do
                if npc:getName() == name then
                    return npc
                end
            end

            error(string.format('No %s', name))
        end

        local function use(instance, name)
            local npc = find(instance, name)
            leader:setPos(npc:getXPos(), npc:getYPos(), npc:getZPos())
            leader.actions:trigger(npc)
        end

        it('moves only the player who uses a conflux, both ways', function()
            local instance = enter()

            use(instance, 'Veridical_Conflux_#1')
            leader.events:updateWithPosition(1000, 1, { x = 1, y = 2, z = 3, rot = 0 })
            leader.events:finish(1000, 1)
            assert(isAt(leader, -86, -660), 'Not on the second floor')
            assert(isAt(member, 140, 138), 'The other one moved too')

            use(instance, 'Veridical_Conflux_#2')
            leader.events:updateWithPosition(1001, 2, { x = 1, y = 2, z = 3, rot = 0 })
            leader.events:finish(1001, 2)
            assert(isAt(leader, 166, 220), 'Not back on the first floor')
        end)

        it('opens a translocator only to those they found', function()
            local instance = enter()

            use(instance, 'Translocator_#1')
            leader.events:updateWithPosition(1020, 2, { x = 1, y = 2, z = 3, rot = 0 })
            leader.events:finish(1020, 2)
            assert(isAt(leader, 160, 160), 'Went to a translocator they never used')

            use(instance, 'Translocator_#2')
            leader.events:finish(1021, 0)
            use(instance, 'Translocator_#1')
            leader.events:updateWithPosition(1020, 2, { x = 1, y = 2, z = 3, rot = 0 })
            leader.events:finish(1020, 2)
            assert(isAt(leader, 332, -600), 'Not at the translocator')
        end)

        it('gives izzat for what falls, and spends it on chests', function()
            local instance = enter()
            local killed   = 0
            for _, mob in pairs(instance:getMobs()) do
                if string.find(mob:getName(), '^Nostos_') and killed < 5 then
                    mob:setHP(0)
                    killed = killed + 1
                end
            end

            wait(1)
            assert(instance:getData().izzat == 1, 'Not one for five')

            local camp = instance:getData().camps[1]
            for _, mobId in ipairs({ camp.halo, unpack(camp.foes) }) do
                GetMobByID(mobId, instance):setHP(0)
            end

            wait(1)
            assert(instance:getData().izzat == 11, string.format('%d izzat, not ten for a camp', instance:getData().izzat))
            assert(find(instance, 'Ethereal_Junction'):getStatus() == xi.status.NORMAL, 'No junction')

            use(instance, 'Chest')
            leader.events:finish(1040, 0)
            wait(1)
            assert(instance:getData().izzat == 1, 'The chest was free')
            assert(find(instance, 'Chest'):getStatus() ~= xi.status.NORMAL, 'The chest is still there')
        end)

        it('ends in the vortex, with gil for what fell', function()
            local instance = enter()
            local gil      = member:getGil()
            for _, mob in pairs(instance:getMobs()) do
                if mob:getName() == 'Nostos_Worm' then
                    mob:setHP(0)
                    break
                end
            end

            wait(1)
            use(instance, 'Otherworldly_Vortex')
            assert(instance:completed(), 'Not over')
            assert(member:getGil() == gil + 5000, 'Wrong gil')
        end)

        it('lets one player leave with the moglophone', function()
            enter()
            leaveWith(member, xi.item.MOGLOPHONE, xi.zone.RABAO)
            leader.assert:inZone(echoes)
        end)
    end)

    describe('Meeble Burrows', function()
        local function enter(course, expedition, zoneId)
            spawnParty(xi.zone.SAUROMUGUE_CHAMPAIGN, xi.keyItem.MOBLIN_PHEROMONE_SACK, 'Utrig')
            leader:setCharVar('MeebleExpedition', course * 10 + expedition)
            leader.entities:gotoAndTrigger('Utrig')
            leader.events:update(5502, bit.bor(1008 + course, bit.lshift(expedition, 16)))
            xi.test.world:tick(xi.tick.TIME)
            leader.events:finish(5502, 4)
            xi.test.world:tick()
            wait(4)
            leader.assert:inZone(zoneId)
            member.assert:inZone(zoneId)

            return assert(leader:getInstance())
        end

        it('starts the expedition that was registered, in its own place', function()
            local instance = enter(2, 5, xi.zone.GHOYUS_REVERIE)
            assert(countUp(instance, 'Silagilith') == 1, 'Wrong mobs')
            assert(isAt(leader, 445, 412), 'Wrong place')

            killAll(instance)
            leaveWith(member, xi.item.TERMINUS_WHISTLE, xi.zone.SAUROMUGUE_CHAMPAIGN)
            leader.events:finish(10000, 0)
            xi.test.world:tick()
            leader.assert:inZone(xi.zone.SAUROMUGUE_CHAMPAIGN)
        end)

        it('leads to another zone for another course', function()
            local instance = enter(4, 2, xi.zone.RUHOTZ_SILVERMINES)
            assert(countUp(instance, 'Skeleton_Aggressor') == 3, 'Wrong mobs')
        end)

        it('opens nothing without a registration', function()
            spawnParty(xi.zone.SAUROMUGUE_CHAMPAIGN, xi.keyItem.MOBLIN_PHEROMONE_SACK, 'Utrig')
            leader.entities:gotoAndTrigger('Utrig')
            leader.events:expectNotInEvent()
        end)
    end)

    describe('Ambuscade', function()
        local function enter(option, primer)
            spawnParty(xi.zone.MHAURA, primer, 'Ambuscade_Tome')

            return queueIn('Ambuscade_Tome', { apply = 374, enter = 378, member = 375 }, option, xi.zone.MAQUETTE_ABDHALJS_LEGION_B)
        end

        local function engage(mob)
            for _, player in ipairs({ leader, member }) do
                player:setUnkillable(true)
            end

            leader.entities:moveTo(mob)
            leader.actions:engage(mob)
            wait(2)
        end

        it('has more foes when it is harder, each stronger once another fell', function()
            for option, amount in pairs({ [3] = 6, [4] = 4, [5] = 3 }) do
                local instance = enter(option, xi.keyItem.AMBUSCADE_PRIMER_VOLUME_ONE)
                local foes     = findUp(instance, '^Sextuple')
                assert(#foes == amount, string.format('%d foes for option %d', #foes, option))
                assert(foes[1]:getMainLvl() == ({ [3] = 129, [4] = 124, [5] = 119 })[option], 'Wrong level')

                if option == 5 then
                    foes[1]:setHP(0)
                    wait(1)
                    assert(foes[3]:getMod(xi.mod.MATT) >= 50, 'No wisdom')
                    foes[2]:addStatusEffect(xi.effect.SILENCE, { power = 1, duration = 60, origin = leader })
                    assert(foes[2]:hasStatusEffect(xi.effect.SILENCE), 'Not silenced')
                    wait(2)
                    foes[2]:setHP(0)
                    wait(1)
                    assert(foes[3]:getMod(xi.mod.ATTP) >= 50, 'No prowess')
                    foes[3]:setHP(0)
                    wait(2)
                    assert(instance:completed() and member:getCurrency('current_hallmarks') == 400, 'Not won')
                    assert(member:getCurrency('gallantry') == 40, 'No badges')
                    member.assert.no:hasKI(xi.keyItem.AMBUSCADE_PRIMER_VOLUME_ONE)
                end
            end
        end)

        it('Ibong Adarna: bombs that are worth a bonus', function()
            local instance = enter(8, xi.keyItem.AMBUSCADE_PRIMER_VOLUME_TWO)
            local ibong    = findUp(instance, '^Ibong')[1]
            engage(ibong)
            assert(#findUp(instance, 'Golden_Bomb') == 0, 'Too soon')

            ibong:setHP(ibong:getMaxHP() * 0.4)
            wait(2)
            assert(instance:getData().reasons.hpp, 'No bomb')
            for _, bomb in ipairs(findUp(instance, 'Golden_Bomb')) do
                bomb:setHP(0)
            end

            wait(2)
            ibong:setHP(0)
            wait(2)
            assert(leader:getCurrency('current_hallmarks') == 500, string.format('%d hallmarks', leader:getCurrency('current_hallmarks')))
            leader.assert.no:hasKI(xi.keyItem.AMBUSCADE_PRIMER_VOLUME_TWO)
        end)

        it('refuses the types that do not exist', function()
            spawnParty(xi.zone.MHAURA, xi.keyItem.AMBUSCADE_PRIMER_VOLUME_ONE, 'Ambuscade_Tome')

            for _, option in ipairs({ 0, 6, 10, 11 }) do
                leader.entities:gotoAndTrigger('Ambuscade_Tome')
                leader.events:update(374, option)
                leader.events:finish(374, 0)
                wait(6)
            end

            leader.entities:gotoAndTrigger('Ambuscade_Tome')
            leader.events:expect({ eventId = 374 })
        end)
    end)
end)
