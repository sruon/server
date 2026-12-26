-----------------------------------
-- Ambuscade
-----------------------------------
-- Ambuscade_Tome : !pos -28.030 -15.500 52.279 249
-- Gorpa-Masorpa  : !pos -27.584 -15.990 52.565 249
-----------------------------------
-- local mhauraID = require('scripts/zones/Mhaura/IDs')
-- local maquetteID = zones[xi.zone.MAQUETTE_ABDHALJS_LEGION_B]
-----------------------------------
xi = xi or {}
xi.ambuscade = {}

-----------------------------------
-- Gorpa-Masorpa
-----------------------------------
xi.ambuscade.onTradeGorpaMasorpa = function(player, npc, trade)
    if player:getEminenceCompleted(499) then
        -- TODO
    end
end

xi.ambuscade.onTriggerGorpaMasorpa = function(player, npc)
    -- RoE Record #499 - Stepping into an Ambuscade
    if player:getEminenceCompleted(499) then
        -- local hideRewards              = 1
        -- local hideAmbusade             = 2
        -- local hideNothingInParticular  = 4
        local mainMenuOptions = 0 -- Made up of above options

        local currentHallmarks = player:getCurrency('current_hallmarks')
        local totalHallmarks = player:getCurrency('total_hallmarks')
        local gallantry = player:getCurrency('gallantry')

        -- Regular menu
        player:startEvent(386, mainMenuOptions, currentHallmarks, totalHallmarks, 0, 8, gallantry, 0, 0)
    else
        if player:getEminenceProgress(499) then
            -- Intro CS
            player:startEvent(385)
        else
            -- Reminder to set RoE
            player:startEvent(384)
        end
    end
end

xi.ambuscade.onEventUpdateGorpaMasorpa = function(player, csid, option, npc)
    if csid == 386 then
        -- Present Hallmarks menu
        if option == 1 then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
        -- ?
        elseif option == 2 then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
        -- Present Total Hallmarks menu
        elseif option == 5 then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
        -- Update Hallmarks and Total Hallmarks menu
        elseif option == 6 then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
        -- Present Gallantry menu
        elseif option == 9 then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
        -- Update Gallantry menu
        elseif option == 10 then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
        -- Update player
        else
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
        end
    end
end

xi.ambuscade.onEventFinishGorpaMasorpa = function(player, csid, option, npc)
    if csid == 385 then
        xi.roe.onRecordTrigger(player, 499)
    end
end
