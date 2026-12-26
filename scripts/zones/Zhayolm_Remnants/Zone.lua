-----------------------------------
-- Zone: Zhayolm_Remnants
-----------------------------------
---@type TZone
local zoneObject = {}

zoneObject.onInitialize = function(zone)
    zone:registerCylindricalTriggerArea(1, 420, -340, 4)
    zone:registerCylindricalTriggerArea(2, 420, -500, 4)
    zone:registerCylindricalTriggerArea(3, 260, -500, 4)
    zone:registerCylindricalTriggerArea(4, 260, -340, 4)
    zone:registerCylindricalTriggerArea(5, 340, -60, 4)
    zone:registerCylindricalTriggerArea(6, 340, 420, 4)
    zone:registerCylindricalTriggerArea(7, 340, 500, 4)
    zone:registerCylindricalTriggerArea(8, -380, -620, 4)
    zone:registerCylindricalTriggerArea(9, -300, -460, 4)
    zone:registerCylindricalTriggerArea(10, -340, -100, 4)
    zone:registerCylindricalTriggerArea(11, -340, 140, 4)
    zone:registerCylindricalTriggerArea(12, -380, 500, 4)
    zone:registerCylindricalTriggerArea(13, -380, 500, 4)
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
