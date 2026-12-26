-----------------------------------
-- ID: 6574
-- Veridical Conflux Shard
-- Takes its user out of a High-Tier Mission Battlefield. The rest of the party can stay.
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
