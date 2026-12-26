-----------------------------------
-- ID: 5938
-- Hiatus Whistle
-- Takes its user out of a Meeble Burrows expedition. The others can stay.
-----------------------------------
---@type TItem
local itemObject = {}

itemObject.onItemCheck = function(target, item, caster)
    return target:getInstance() and 0 or xi.msg.basic.ITEM_UNABLE_TO_USE
end

itemObject.onItemUse = function(target)
    local reached = target:getInstance():getData().reached or 0

    target:startEvent(reached > 0 and 305 or 302, 0, 0, 0, 0, 0, 0, 0, 1)
end

return itemObject
