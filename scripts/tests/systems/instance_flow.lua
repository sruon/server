-----------------------------------
-- One instance of each kind, from its entrance to its exit, and the rules every instance shares.
-----------------------------------
local zoning = require('scripts.tests.helpers.zoning')

-- The request is served at the end of a time tick.
local function awaitInstance(player, zoneId, name)
    xi.test.world:tick(xi.tick.TIME)

    local instance = player:getInstance()
    assert(instance, 'The instance was not created')
    assert(instance:getZone():getID() == zoneId and instance:getName() == name, string.format('Got %s', instance:getName()))

    return instance
end

-- For instances nobody can walk into yet.
local function createAndEnter(player, zoneId, name)
    player:createInstance(zoneId, name)
    awaitInstance(player, zoneId, name)
    xi.test.world:tick()
    player.assert:inZone(zoneId)

    return player:getInstance()
end

-- What a player gets on arrival is handed out shortly after the zone change.
local function settle()
    for _ = 1, 3 do
        xi.test.world:tick()
    end
end

local function countAlive(instance)
    local alive = 0
    for _, mob in pairs(instance:getMobs()) do
        if mob:isAlive() then
            alive = alive + 1
        end
    end

    return alive
end

describe('Instance flow', function()
    describe('mission: The Black Coffin', function()
        ---@type CClientEntityPair
        local leader
        ---@type CClientEntityPair
        local member

        local function prepare(player)
            player:setMissionStatus(xi.mission.log_id.TOAU, 1)
            player:addKeyItem(xi.keyItem.EPHRAMADIAN_GOLD_COIN)
        end

        local function spawn()
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.ARRAPAGO_REEF, level = 75 })
            player:addMission(xi.mission.log_id.TOAU, xi.mission.id.toau.THE_BLACK_COFFIN)
            player.entities:moveTo('Cutter')

            return player
        end

        before_each(function()
            leader = spawn()
            member = spawn()
            leader.actions:inviteToParty(member)
            member.actions:acceptPartyInvite()
            prepare(leader)
        end)

        local function enter()
            leader.entities:gotoAndTrigger('Cutter')
            leader.events:update(221, 0)
            awaitInstance(leader, xi.zone.THE_ASHU_TALIF, 'the_black_coffin')
            leader.events:finish(221, 4)
            xi.test.world:tick()
            leader.assert:inZone(xi.zone.THE_ASHU_TALIF)
            settle()

            return leader:getInstance()
        end

        it('turns away a player without the coin', function()
            leader:delKeyItem(xi.keyItem.EPHRAMADIAN_GOLD_COIN)
            leader.entities:gotoAndTrigger('Cutter')
            leader.events:expectNotInEvent()
        end)

        it('turns away a party with a member who lacks the coin', function()
            leader.entities:gotoAndTrigger('Cutter')
            leader.events:update(221, 0)
            xi.test.world:tick(xi.tick.TIME)
            assert(not leader:getInstance(), 'The instance was created')
        end)

        it('brings the party in and takes the coins', function()
            prepare(member)

            local instance = enter()
            member.assert:inZone(xi.zone.THE_ASHU_TALIF)

            assert(member:getInstance():getName() == instance:getName())
            assert(#instance:getChars() == 2, 'The party is not in one run')
            leader.assert.no:hasKI(xi.keyItem.EPHRAMADIAN_GOLD_COIN)
            member.assert.no:hasKI(xi.keyItem.EPHRAMADIAN_GOLD_COIN)
        end)

        it('spawns the captain after the first wave, and sends players back on a win', function()
            prepare(member)

            local ID       = zones[xi.zone.THE_ASHU_TALIF]
            local instance = enter()
            assert(countAlive(instance) == 6, string.format('%d mobs up at the start', countAlive(instance)))

            instance:setProgress(5)
            assert(GetMobByID(ID.mob.ASHU_CAPTAIN_OFFSET, instance):isSpawned(), 'The captain did not spawn')

            instance:complete()
            leader.events:expect({ eventId = 102 })
            leader.assert:inZone(xi.zone.ARRAPAGO_REEF)
            assert(leader:getMissionStatus(xi.mission.log_id.TOAU) == 2)
        end)
    end)

    describe('quest: Light in the Darkness', function()
        ---@type CClientEntityPair
        local player
        local instance

        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.PASHHOW_MARSHLANDS_S, level = 75 })
            player:addKeyItem(xi.keyItem.MINE_SHAFT_KEY)
            player.entities:gotoAndTrigger('Corroded_Door')
            player.events:update(3, 0)
            awaitInstance(player, xi.zone.RUHOTZ_SILVERMINES, 'light_in_the_darkness')
            player.events:finish(3, 4)
            xi.test.world:tick()
            player.assert:inZone(xi.zone.RUHOTZ_SILVERMINES)
            settle()
            instance = player:getInstance()
        end)

        it('is won by killing seven Quadav', function()
            player.assert.no:hasKI(xi.keyItem.MINE_SHAFT_KEY)
            assert(countAlive(instance) == 10, string.format('%d mobs up at the start', countAlive(instance)))

            local killed = 0
            for _, mob in pairs(instance:getMobs()) do
                if killed < 7 then
                    player:claimAndKillMob(mob)
                    killed = killed + 1
                end
            end

            xi.test.world:skipTime(2)
            assert(instance:completed(), 'Seven kills did not win')
            player.events:expect({ eventId = 10000 })
            player.assert:inZone(xi.zone.PASHHOW_MARSHLANDS_S)
        end)

        it('sends the player back at once on a loss', function()
            instance:fail()
            xi.test.world:tick()
            player.assert:inZone(xi.zone.PASHHOW_MARSHLANDS_S)
        end)
    end)

    describe('assault: Requiem', function()
        ---@type CClientEntityPair
        local player

        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.CAEDARVA_MIRE, level = 75 })
            player:addAssault(xi.assault.mission.REQUIEM)
            player:addKeyItem(xi.keyItem.PERIQIA_ASSAULT_ORDERS)
            player:addKeyItem(xi.keyItem.ASSAULT_ARMBAND)
            GetCachedInstanceScript(xi.zone.PERIQIA, 'requiem') -- registered when its zone loads, which tests do on first use
            xi.test.world:setSetting('main.ASSAULT_MINIMUM', 1)
        end)

        -- The two low bits of the option pick the level cap.
        local function enter(capIndex)
            player.entities:gotoAndTrigger('_273')
            player.events:update(143, capIndex)
            awaitInstance(player, xi.zone.PERIQIA, 'requiem')
            player.events:finish(143, 4)
            xi.test.world:tick()
            player.assert:inZone(xi.zone.PERIQIA)
            settle()

            return player:getInstance()
        end

        it('turns away a player without an armband', function()
            player:delKeyItem(xi.keyItem.ASSAULT_ARMBAND)
            player.entities:gotoAndTrigger('_273')
            player.events:expectNotInEvent()
        end)

        it('takes the armband and pays the entry points', function()
            enter(0)
            player.assert.no:hasKI(xi.keyItem.ASSAULT_ARMBAND)
            assert(player:getCharVar('assaultEntered') == xi.assault.mission.REQUIEM)
            assert(player:getAssaultPoint(xi.assault.assaultArea.PERIQIA) == 100)
        end)

        it('lowers the mobs with the level cap', function()
            local ID       = zones[xi.zone.PERIQIA]
            local instance = enter(1)
            assert(instance:getLevelCap() == 70, string.format('The cap is %d', instance:getLevelCap()))

            local level = GetMobByID(ID.mob.PUTRID_IMMORTAL_GUARD, instance):getMainLvl()
            assert(level <= 75, string.format('The guard is level %d', level))
        end)

        it('ends at the Rune of Release once the undead are gone', function()
            local ID       = zones[xi.zone.PERIQIA]
            local instance = enter(0)
            local rune     = assert(GetNPCByID(ID.npc.RUNE_OF_RELEASE, instance))
            assert(rune:getStatus() ~= xi.status.NORMAL, 'The rune is out at the start')

            instance:setProgress(18)
            assert(instance:completed(), 'Eighteen kills did not win')
            assert(rune:getStatus() == xi.status.NORMAL, 'The rune is not out')
            player.events:expectNotInEvent()

            player.entities:gotoAndTrigger(rune)
            player.events:finish(100, 1)
            player.events:expect({ eventId = 102 })
            player.assert:inZone(xi.zone.CAEDARVA_MIRE)
            assert(player:getCharVar('AssaultComplete') == 1)
        end)

        it('sends the player back through the failure event', function()
            enter(0):fail()
            player.events:expect({ eventId = 102 })
            player.assert:inZone(xi.zone.CAEDARVA_MIRE)
            assert(player:getCharVar('AssaultFailed') == 1)
        end)
    end)

    describe('Salvage: Zhayolm Remnants', function()
        ---@type CClientEntityPair
        local player
        local instance

        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS, level = 75 })
            player:addKeyItem(xi.keyItem.REMNANTS_PERMIT)
            player:createInstance(xi.zone.ZHAYOLM_REMNANTS, 'zhayolm_remnants')
            awaitInstance(player, xi.zone.ZHAYOLM_REMNANTS, 'zhayolm_remnants')
        end)

        it('seals the player and starts on the first floor', function()
            player:setPos(0, 0, 0, 0, xi.zone.ZHAYOLM_REMNANTS)
            xi.test.world:tick()
            player.assert:inZone(xi.zone.ZHAYOLM_REMNANTS)
            settle()
            instance = assert(player:getInstance())

            player.assert:hasEffect(xi.effect.ENCUMBRANCE_I)
            player.assert:hasEffect(xi.effect.DEBILITATION)
            player.assert.no:hasKI(xi.keyItem.REMNANTS_PERMIT)
            assert(instance:getStage() == 1 and countAlive(instance) > 0, 'The first floor is empty')
        end)

        it('clears the floor and plays the exit event on a loss', function()
            player:setPos(0, 0, 0, 0, xi.zone.ZHAYOLM_REMNANTS)
            xi.test.world:tick()
            settle()
            instance = assert(player:getInstance())

            instance:fail()
            player.events:expect({ eventId = 1 })
            player.assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
        end)
    end)

    describe('Nyzul Isle Investigation', function()
        ---@type CClientEntityPair
        local player

        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS, level = 75 })
            player:addKeyItem(xi.keyItem.NYZUL_ISLE_ASSAULT_ORDERS)
            player.entities:gotoAndTrigger('_20m')
            player.events:update(405, 0)
            awaitInstance(player, xi.zone.NYZUL_ISLE, 'nyzul_isle_investigation')
        end)

        -- The runic seal cancels its own event, then plays the transport.
        it('is entered through two events in a row', function()
            player.events:finish(405, utils.EVENT_CANCELLED_OPTION)
            player.events:finish(116, 1)
            xi.test.world:tick()
            player.assert:inZone(xi.zone.NYZUL_ISLE)
            settle()
            player.assert.no:hasKI(xi.keyItem.NYZUL_ISLE_ASSAULT_ORDERS)
            assert(player:getCharVar('assaultEntered') ~= 0)
        end)

        it('sends the player back through the exit event on a loss', function()
            player.events:finish(405, utils.EVENT_CANCELLED_OPTION)
            player.events:finish(116, 1)
            xi.test.world:tick()
            settle()
            player.events:expect({ eventId = 51 })

            player:getInstance():fail()
            player.events:expect({ eventId = 1 })
            player.assert:inZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
        end)
    end)

    describe('Ambuscade', function()
        it('plays the exit event on a loss and returns the player to Mhaura', function()
            local player   = xi.test.world:spawnPlayer({ zone = xi.zone.MHAURA, level = 75 })
            local instance = createAndEnter(player, xi.zone.MAQUETTE_ABDHALJS_LEGION_B, 'ambuscade')

            instance:fail()
            player.events:expect({ eventId = 10001 })
            player.assert:inZone(xi.zone.MHAURA)
        end)
    end)

    describe('Doomvoid', function()
        it('takes the player in and lets them out on a loss', function()
            local player   = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S, level = 75 })
            local instance = createAndEnter(player, xi.zone.GHOYUS_REVERIE, 'doomvoid')

            instance:fail()
            xi.test.world:tick()
            player.assert.no:inZone(xi.zone.GHOYUS_REVERIE)
        end)
    end)

    describe('shared rules', function()
        local function enterRequiem()
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.CAEDARVA_MIRE, level = 75 })
            player:addAssault(xi.assault.mission.REQUIEM)
            player:createInstance(xi.zone.PERIQIA, 'requiem')
            awaitInstance(player, xi.zone.PERIQIA, 'requiem')
            player:setPos(0, 0, 0, 0, xi.zone.PERIQIA)
            xi.test.world:tick()
            player.assert:inZone(xi.zone.PERIQIA)
            settle()

            return player
        end

        it('fails when the time runs out', function()
            local player   = enterRequiem()
            local instance = assert(player:getInstance())

            xi.test.world:skipTime(29 * 60)
            assert(not instance:failed(), 'Failed a minute early')
            xi.test.world:skipTime(70)
            assert(instance:failed(), 'Still running after the time limit')
        end)

        it('fails three minutes after everyone fell', function()
            local player   = enterRequiem()
            local instance = assert(player:getInstance())

            player:setHP(0)
            xi.test.world:skipTime(2)
            xi.test.world:skipTime(170)
            assert(not instance:failed(), 'Failed early')
            xi.test.world:skipTime(20)
            assert(instance:failed(), 'Still running after a wipe')
        end)

        it('keeps two runs of one instance apart', function()
            local ID     = zones[xi.zone.PERIQIA]
            local first  = enterRequiem()
            local second = enterRequiem()

            local guard = assert(GetMobByID(ID.mob.PUTRID_IMMORTAL_GUARD, first:getInstance()))
            local twin  = assert(GetMobByID(ID.mob.PUTRID_IMMORTAL_GUARD, second:getInstance()))
            first:claimAndKillMob(guard)
            assert(guard:isDead() and twin:isAlive(), 'A kill reached the other run')

            assert(first:getInstance():getProgress() == 1 and second:getInstance():getProgress() == 0, 'Progress reached the other run')
            assert(#first:getInstance():getChars() == 1, 'Both players are in one run')

            first:getInstance():fail()
            assert(not second:getInstance():failed(), 'A loss reached the other run')
        end)

        it('puts a player who logs back in into their run', function()
            local player = enterRequiem()
            local other  = xi.test.world:spawnPlayer({ zone = xi.zone.CAEDARVA_MIRE, level = 75 })
            local run    = assert(player:getInstance())
            other:setInstance(run)
            other:setPos(0, 0, 0, 0, xi.zone.PERIQIA)
            xi.test.world:tick()

            player.network:drain()
            zoning.zoneOut(player, xi.zone.PERIQIA)
            player.network:zoneIn()
            player.assert:inZone(xi.zone.PERIQIA)
            assert(player:getInstance() and #player:getInstance():getChars() == 2, 'The player is not back in the run')
        end)

        it('puts a player without a run at the exit', function()
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.CAEDARVA_MIRE, level = 75 })
            player:setPos(0, 0, 0, 0, xi.zone.PERIQIA)
            xi.test.world:tick()
            xi.test.world:tick()
            player.assert:inZone(xi.zone.CAEDARVA_MIRE)
        end)

        it('picks the exit into the zone a player came from', function()
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.NORTH_GUSTABERG_S, level = 75 })
            player:setPos(0, 0, 0, 0, xi.zone.RUHOTZ_SILVERMINES)
            xi.test.world:tick()
            xi.test.world:tick()
            player.assert:inZone(xi.zone.NORTH_GUSTABERG_S)
        end)
    end)
end)
