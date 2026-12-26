-----------------------------------
-- TOAU-15: The Black Coffin
-- !instance 60 the_black_coffin
-----------------------------------
local ID = zones[xi.zone.THE_ASHU_TALIF]
-----------------------------------
local content = Instance:new()

function content:canJoin(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.THE_BLACK_COFFIN and
        player:hasKeyItem(xi.keyItem.EPHRAMADIAN_GOLD_COIN)
end

function content:canRegister(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.THE_BLACK_COFFIN
end

function content:onFirstEnter(player, instance)
    player:messageSpecial(ID.text.FADES_INTO_NOTHINGNESS, xi.keyItem.EPHRAMADIAN_GOLD_COIN)
    player:delKeyItem(xi.keyItem.EPHRAMADIAN_GOLD_COIN)
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
    player:addTempItem(xi.item.CAGE_OF_CUTTER_FIREFLIES)
end

-- The second wave comes once the first is dead. It can not be targeted until everyone landed.
function content:onProgress(instance, progress)
    if progress ~= 5 then
        return
    end

    local captain = SpawnMob(ID.mob.ASHU_CAPTAIN_OFFSET, instance)

    for mobId = ID.mob.ASHU_CAPTAIN_OFFSET + 1, ID.mob.ASHU_CAPTAIN_OFFSET + 4 do
        local mob = SpawnMob(mobId, instance)
        if mob then
            mob:setUntargetable(true)
            mob:hideName(true)
            mob:stun(5000)
            mob:timer(5000, function(mobArg)
                mobArg:setUntargetable(false)
                mobArg:hideName(false)
            end)
        end
    end

    -- Gessho engages the second wave by himself.
    local gessho = GetMobByID(ID.mob.GESSHO, instance)
    if gessho and gessho:isAlive() then
        gessho:timer(5000, function(gesshoArg)
            gesshoArg:updateEnmity(GetMobByID(ID.mob.ASHU_CAPTAIN_OFFSET + 1, instance))
        end)
    end

    -- Captain jumps down after 10s (message + animation) then lands at 12s
    if captain then
        captain:timer(10000, function(m)
            m:setLocalVar('jump', 1)
            m:showText(m, ID.text.OVERPOWERED_CREW)
            m:entityAnimationPacket(xi.animationString.JUMP_0)
        end)

        captain:timer(12000, function(m)
            local pos = { x = 0, y = -22, z = 13, rot = 192 }
            m:setLocalVar('jump', 2)
            m:setPos(pos.x, pos.y, pos.z, pos.rot)
            m:setSpawn(pos.x, pos.y, pos.z, pos.rot)
            m:entityAnimationPacket(xi.animationString.JUMP_1)
            m:showText(m, ID.text.TEST_YOUR_BLADES)
            m:timer(2000, function(captainArg)
                captainArg:hideName(false)
                captainArg:setUntargetable(false)
                captainArg:setMobMod(xi.mobMod.NO_MOVE, 0)
            end)
        end)
    end
end

function content:onComplete(instance)
    local gessho = GetMobByID(ID.mob.GESSHO, instance)
    if gessho then
        gessho:setBehavior(bit.band(gessho:getBehavior(), bit.bnot(xi.behavior.NO_DESPAWN)))
    end

    for _, mob in pairs(instance:getMobs()) do
        DespawnMob(mob:getID(), instance)
    end

    for _, player in pairs(instance:getChars()) do
        if
            player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.THE_BLACK_COFFIN and
            player:getMissionStatus(xi.mission.log_id.TOAU) == 1
        then
            player:setMissionStatus(xi.mission.log_id.TOAU, 2)
        end
    end
end

return content
