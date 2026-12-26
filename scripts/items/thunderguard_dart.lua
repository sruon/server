-----------------------------------
-- ID: 5442
-- Thunderguard Dart
-- Catches the marids of the assault Marids in the Mist. It works better the more a marid is hurt.
-----------------------------------
---@type TItem
local itemObject = {}

local secondsUntilSleep = 3

itemObject.onItemCheck = function(target, item, caster)
    if
        target:getZoneID() == xi.zone.MAMOOL_JA_TRAINING_GROUNDS and
        target:getName() == 'Marid'
    then
        return 0
    end

    return xi.msg.basic.ITEM_UNABLE_TO_USE
end

itemObject.onItemUse = function(target, user)
    local instance   = target:getInstance()
    local dartOffset = zones[target:getZoneID()].text.DART_OFFSET

    target:showText(target, dartOffset)
    target:timer(secondsUntilSleep * 1000, function(marid)
        if not marid:isAlive() then
            return
        end

        -- Capture needed for the odds. The wikis have it certain near the end, and unlikely above half.
        local roll = math.randomInt(1, 100)
        if roll > marid:getHPP() * 2 then
            marid:showText(marid, dartOffset + 1)
            marid:setLocalVar('isCaught', 1)
            DespawnMob(marid:getID(), instance)
        elseif roll % 2 == 0 then
            marid:showText(marid, dartOffset + 2)
        else
            marid:showText(marid, dartOffset + 3)
        end
    end)
end

return itemObject
