-----------------------------------
-- Maiden of the Dusk, from the Veridical Conflux in Selbina to the way out.
-----------------------------------
local scriptErrors = require('scripts.tests.helpers.script_errors')

describe('High-Tier Mission Battlefield: Maiden of the Dusk', function()
    after_each(scriptErrors.assertNoneInInstances)

    local arena = xi.zone.WALK_OF_ECHOES_P1
    local gem   = xi.keyItem.MAIDEN_PHANTOM_GEM
    local shard = xi.item.VERIDICAL_CONFLUX_SHARD

    ---@type CClientEntityPair
    local leader
    ---@type CClientEntityPair
    local member

    -- The menu sends the battle in the low bits, and the difficulty from bit 14.
    local function option(slot, difficulty)
        return bit.bor(slot, bit.lshift(difficulty, 14))
    end

    local function spawn()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.SELBINA, job = xi.job.WAR, level = 99 })
        player:addKeyItem(gem)
        player.entities:moveTo('Veridical_Conflux')

        return player
    end

    -- A tick takes time too.
    local function wait(seconds)
        local finish = xi.test.world:getSteadyTime() + seconds
        while xi.test.world:getSteadyTime() < finish do
            xi.test.world:skipTime(1)
        end
    end

    local function apply(picked)
        leader.entities:gotoAndTrigger('Veridical_Conflux')
        leader.events:update(10037, picked)
        leader.events:finish(10037, 0)
        wait(6)
        xi.test.world:tick(xi.tick.TIME)
    end

    -- "Toggle auto-transport" in the menu.
    local function toggle()
        leader.entities:gotoAndTrigger('Veridical_Conflux')
        leader.events:finish(10037, bit.lshift(1, 24))
    end

    local function enter()
        toggle()
        apply(option(4, 5))

        for _, player in ipairs({ leader, member }) do
            player.events:finish(10038, 0)
        end

        xi.test.world:tick()
        wait(4)
        leader.assert:inZone(arena)
        member.assert:inZone(arena)

        return assert(leader:getInstance())
    end

    -- Keeps everyone alive through her moves.
    local function protect()
        for _, player in ipairs({ leader, member }) do
            player:setUnkillable(true)
        end
    end

    local function useShard(player)
        player.actions:useItem(player, assert(player:findItem(shard, xi.inv.TEMP_ITEMS)):getSlotID(), xi.inv.TEMP_ITEMS)
        wait(14)
        player.events:finish(10000, 0)
        xi.test.world:tick()
    end

    before_each(function()
        leader = spawn()
        member = spawn()
        leader.actions:inviteToParty(member)
        member.actions:acceptPartyInvite()
    end)

    it('opens no menu without a gem', function()
        leader:delKeyItem(gem)
        leader.entities:gotoAndTrigger('Veridical_Conflux')
        leader.events:expectNotInEvent()
    end)

    it('refuses other battles and difficulties', function()
        for _, picked in ipairs({ option(3, 5), option(4, 1), option(4, 4), option(4, 0) }) do
            apply(picked)
            leader.entities:gotoAndTrigger('Veridical_Conflux')
            leader.events:expect({ eventId = 10037 })
        end
    end)

    it('refuses a party with a member who lacks the gem', function()
        member:delKeyItem(gem)
        apply(option(4, 5))
        leader.entities:gotoAndTrigger('Veridical_Conflux')
        leader.events:expect({ eventId = 10037 })
    end)

    it('lets the leader walk in when auto-transport is off', function()
        apply(option(4, 5))
        assert(not leader:getInstance(), 'Taken in without asking')

        leader.entities:gotoAndTrigger('Veridical_Conflux')
        leader.events:update(10041, 1)
        xi.test.world:tick(xi.tick.TIME)
        leader.events:finish(10041, 2)
        member.events:finish(10038, 0)
        xi.test.world:tick()
        leader.assert:inZone(arena)
        member.assert:inZone(arena)
    end)

    it('takes nobody in when someone lost their gem while waiting', function()
        toggle()
        leader.entities:gotoAndTrigger('Veridical_Conflux')
        leader.events:update(10037, option(4, 5))
        leader.events:finish(10037, 0)
        member:delKeyItem(gem)
        wait(6)
        xi.test.world:tick(xi.tick.TIME)
        assert(not leader:getInstance() and not member:getInstance(), 'Someone has a run')
    end)

    it('drops the application after three minutes', function()
        apply(option(4, 5))
        xi.test.world:skipTime(190)
        leader.entities:gotoAndTrigger('Veridical_Conflux')
        leader.events:expect({ eventId = 10037 })
    end)

    it('brings the party in, takes the gems and hands out the shards', function()
        local instance = enter()
        assert(#instance:getChars() == 2, 'The party is not in one run')

        for _, player in ipairs({ leader, member }) do
            player.assert.no:hasKI(gem)
            assert(player:hasItem(shard, xi.inv.TEMP_ITEMS), 'No shard')
        end
    end)

    it('raises the ring when she engages, and the ring strikes who comes close', function()
        local instance = enter()
        local ID       = zones[arena]
        local lilith   = assert(GetMobByID(ID.mob.LADY_LILITH, instance))
        local ring     = assert(GetMobByID(ID.mob.RING_GYVES[1], instance))
        assert(lilith:isSpawned() and not ring:isSpawned(), 'Wrong mobs at the start')

        protect()
        lilith:updateEnmity(leader)
        wait(3)
        for _, gyveId in ipairs(ID.mob.RING_GYVES) do
            assert(assert(GetMobByID(gyveId, instance)):isSpawned(), 'A gyve of the ring is missing')
        end

        -- Out of reach of everything she has.
        leader:setPos(-700, -17, -190)
        member:setPos(ring:getXPos(), ring:getYPos(), ring:getZPos() + 3)
        member:setHP(member:getMaxHP())
        local struck = stub('xi.actions.mobskills.gyves_attack.onMobWeaponSkill', 1)
        wait(18)
        struck:called(2)
    end)

    it('raises two gyves at most, and they lower magic evasion', function()
        local instance = enter()
        local ID       = zones[arena]
        local lilith   = assert(GetMobByID(ID.mob.LADY_LILITH, instance))
        local first    = assert(GetMobByID(ID.mob.SUMMONED_GYVES[1], instance))
        local second   = assert(GetMobByID(ID.mob.SUMMONED_GYVES[2], instance))

        protect()
        leader:setPos(-700, -13.27, -145)
        member:setPos(-701, -13.27, -145)
        lilith:updateEnmity(leader)
        wait(2)

        lilith:useMobAbility(xi.mobSkill.PETALINE_TEMPEST_4189, leader)
        wait(12)
        assert(first:isSpawned(), 'No gyve after a TP move')
        assert(not second:isSpawned(), 'One move raised both gyves')
        assert(first:checkDistance(leader) < 6, 'The gyve is not where her target stands')
        wait(4)
        leader.assert:hasEffect(xi.effect.MAGIC_EVASION_DOWN)

        for _ = 1, 3 do
            lilith:useMobAbility(xi.mobSkill.PETALINE_TEMPEST_4189, leader)
            wait(12)
        end

        assert(second:isSpawned(), 'No second gyve')
    end)

    it('uses Moonlight Veil only when she is low', function()
        local instance = enter()
        local lilith   = assert(GetMobByID(zones[arena].mob.LADY_LILITH, instance))
        local check    = xi.actions.mobskills.moonlight_veil.onMobSkillCheck

        assert(check(leader, lilith, nil) == 1, 'Ready at full HP')
        lilith:setHP(lilith:getMaxHP() * 0.3)
        assert(check(leader, lilith, nil) == 0, 'Not ready at 30% HP')
    end)

    it('pays a chapter each, and lets one leave while the other stays for six minutes', function()
        local instance = enter()
        local ID       = zones[arena]

        leader:claimAndKillMob(assert(GetMobByID(ID.mob.LADY_LILITH, instance)))
        wait(2)
        assert(instance:completed(), 'Not won')

        for _, player in ipairs({ leader, member }) do
            local chapters = 0
            for chapter = xi.item.COPY_OF_REMS_TALE_CHAPTER_6, xi.item.COPY_OF_REMS_TALE_CHAPTER_10 do
                chapters = chapters + player:getItemCount(chapter)
            end

            assert(chapters == 1, string.format('%d chapters', chapters))
        end

        useShard(member)
        member.assert:inZone(xi.zone.SELBINA)
        leader.assert:inZone(arena)

        xi.test.world:skipTime(300)
        leader.events:expectNotInEvent()
        xi.test.world:skipTime(60)
        wait(2)
        leader.events:finish(10000, 0)
        xi.test.world:tick()
        leader.assert:inZone(xi.zone.SELBINA)
    end)

    it('sends everyone back when the time runs out', function()
        local instance = enter()

        xi.test.world:skipTime(30 * 60)
        wait(2)
        assert(instance:failed(), 'Still running after the time limit')

        for _, player in ipairs({ leader, member }) do
            player.events:finish(10000, 0)
        end

        xi.test.world:tick()
        leader.assert:inZone(xi.zone.SELBINA)
        member.assert:inZone(xi.zone.SELBINA)
    end)
end)
