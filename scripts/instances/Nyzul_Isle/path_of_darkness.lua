-----------------------------------
-- TOAU-42: Path of Darkness
-- !instance 77 path_of_darkness
-----------------------------------
local ID = zones[xi.zone.NYZUL_ISLE]
-----------------------------------
local content = Instance:new()

function content:canJoin(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.PATH_OF_DARKNESS
end

function content:canRegister(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.PATH_OF_DARKNESS and
        player:hasKeyItem(xi.keyItem.NYZUL_ISLE_ROUTE) and
        player:getMissionStatus(xi.mission.log_id.TOAU) == 1
end

-- Amnaf's script asks for the stage when he spawns.
function content:onCreated(instance, leader)
    instance:setStage(1)
end

function content:onFirstEnter(player, instance)
    -- NOTE: Captures show the time limit before the key item fades.
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)

    if player:hasKeyItem(xi.keyItem.NYZUL_ISLE_ROUTE) then
        player:delKeyItem(xi.keyItem.NYZUL_ISLE_ROUTE)
        player:messageSpecial(ID.text.FADES_INTO_NOTHINGNESS, xi.keyItem.NYZUL_ISLE_ROUTE)
    end

    player:addTempItem(xi.item.UNDERSEA_RUINS_FIREFLIES)
end

-- Amnaf with four gears, the same again further in, then the Psycheflayer he turns into.
function content:onProgress(instance, progress)
    if self:isAnyAlive(instance, { 'Amnaf_BLU', 'Imperial_Gear', 'Amnaf_Psycheflayer' }) then
        return
    end

    local stage = instance:getStage() + 1
    if stage > 3 then
        instance:complete()
        return
    end

    instance:setStage(stage)

    -- Naja walks to the next fight and waits for someone to start it.
    local naja = GetMobByID(ID.mob.NAJA_SALAHEEM, instance)
    if naja then
        naja:setLocalVar('ready', 0)
        naja:setLocalVar('Stage', stage)
    end

    if stage == 2 then
        SpawnMob(ID.mob.AMNAF_BLU, instance)
        return
    end

    SpawnMob(ID.mob.AMNAF_PSYCHEFLAYER, instance)

    local door = GetNPCByID(ID.npc.DOOR_OFFSET + 8, instance)
    if door then
        door:setAnimation(xi.animation.OPEN_DOOR)
    end
end

function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        if
            player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.PATH_OF_DARKNESS and
            player:getMissionStatus(xi.mission.log_id.TOAU) == 1
        then
            player:setMissionStatus(xi.mission.log_id.TOAU, 2)
        end
    end
end

return content
