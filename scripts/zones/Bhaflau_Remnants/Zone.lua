-----------------------------------
-- Zone: Bhaflau_Remnants
-----------------------------------
---@type TZone
local zoneObject = {}

zoneObject.onInitialize = function(zone)
    zone:registerCylindricalTriggerArea(1, 340, -420, 4)
    zone:registerCylindricalTriggerArea(2, 260, 300, 4)
    zone:registerCylindricalTriggerArea(3, 300, 60, 4)
    zone:registerCylindricalTriggerArea(4, 420, 300, 4)
    zone:registerCylindricalTriggerArea(5, 380, 60, 4)
    zone:registerCylindricalTriggerArea(6, -460, -500, 4)
    zone:registerCylindricalTriggerArea(7, -220, -500, 4)
    zone:registerCylindricalTriggerArea(8, -340, 60, 4)
    zone:registerCylindricalTriggerArea(9, -380, 380, 4)
    zone:registerCylindricalTriggerArea(10, -300, 380, 4)
end

-- The permit is taken a moment after arrival. A player who logs back in has none and skips the introduction.
zoneObject.onZoneIn = function(player, prevZone)
    if player:hasKeyItem(xi.keyItem.REMNANTS_PERMIT) then
        return 101
    end

    return -1
end

zoneObject.onTriggerAreaEnter = function(player, triggerArea)
end

zoneObject.onEventUpdate = function(player, csid, option, npc)
end

zoneObject.onEventFinish = function(player, csid, option, npc)
end

return zoneObject
