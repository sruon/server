-----------------------------------
-- TOAU-31: Shades of Vengeance
-- !instance 56 shades_of_vengeance
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------
local content = Instance:new()

function content:canJoin(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) > xi.mission.id.toau.SHADES_OF_VENGEANCE or
        player:hasKeyItem(xi.keyItem.PERIQIA_ASSAULT_AREA_ENTRY_PERMIT)
end

function content:canRegister(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.SHADES_OF_VENGEANCE and
        player:hasKeyItem(xi.keyItem.PERIQIA_ASSAULT_AREA_ENTRY_PERMIT)
end

function content:onFirstEnter(player, instance)
    if player:hasKeyItem(xi.keyItem.PERIQIA_ASSAULT_AREA_ENTRY_PERMIT) then
        player:messageSpecial(ID.text.FADES_INTO_NOTHINGNESS, xi.keyItem.PERIQIA_ASSAULT_AREA_ENTRY_PERMIT)
        player:delKeyItem(xi.keyItem.PERIQIA_ASSAULT_AREA_ENTRY_PERMIT)
    end

    player:addTempItem(xi.item.CAGE_OF_DVUCCA_FIREFLIES)
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
end

-- Three of the ten are enough (FFO Wiki, FFXIclopedia). BG Wiki says it takes a random amount.
function content:onProgress(instance, progress)
    if progress >= 3 then
        instance:complete()
    end
end

function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        if player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.SHADES_OF_VENGEANCE then
            player:setMissionStatus(xi.mission.log_id.TOAU, 1)
        end
    end
end

-- The permit can be replaced on the next Vana'diel day.
function content:onFail(instance)
    for _, player in pairs(instance:getChars()) do
        if player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.SHADES_OF_VENGEANCE then
            player:setCharVar('Mission[4][30]Timer', VanadielUniqueDay() + 1)
        end
    end
end

return content
