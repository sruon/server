-----------------------------------
-- TOAU-44: Nashmeira's Plea
-- !instance 77 nashmeiras_plea
-----------------------------------
local ID = zones[xi.zone.NYZUL_ISLE]
-----------------------------------
local content = Instance:new()

function content:canJoin(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.NASHMEIRAS_PLEA
end

function content:canRegister(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.NASHMEIRAS_PLEA and
        player:hasKeyItem(xi.keyItem.MYTHRIL_MIRROR) and
        player:getMissionStatus(xi.mission.log_id.TOAU) == 1
end

function content:onFirstEnter(player, instance)
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
    player:delKeyItem(xi.keyItem.MYTHRIL_MIRROR)
end

-- Raubahn falls three times and Razfahd gives in at half health, in any order. Then Alexander wakes up.
function content:onProgress(instance, progress)
    if progress == 4 then
        local entryPos = instance:getEntryPos()

        DespawnMob(ID.mob.RAUBAHN, instance)
        DespawnMob(ID.mob.RAZFAHD, instance)

        for _, player in pairs(instance:getChars()) do
            player:startEvent(203)
            player:setPos(entryPos.x, entryPos.y, entryPos.z, entryPos.rot)
        end

        SpawnMob(ID.mob.ALEXANDER, instance)
    elseif progress > 4 then
        instance:complete()
    end
end

function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        if
            player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.NASHMEIRAS_PLEA and
            player:getMissionStatus(xi.mission.log_id.TOAU) == 1
        then
            player:setMissionStatus(xi.mission.log_id.TOAU, 2)
        end
    end
end

return content
