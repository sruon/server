-----------------------------------
-- ID: 6514
-- Reisenjima Cage
-- Takes its user out of Omen. The others can stay.
-----------------------------------
---@type TItem
local itemObject = {}

itemObject.onItemCheck = function(target, item, caster)
    return target:getInstance() and 0 or xi.msg.basic.ITEM_UNABLE_TO_USE
end

itemObject.onItemUse = function(target)
    target:startEvent(10000, 0, 0, 0, 0, 0, 0, 0, 2)
end

return itemObject
