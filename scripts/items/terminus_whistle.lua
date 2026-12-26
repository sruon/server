-----------------------------------
-- ID: 5939
-- Terminus Whistle
-- Ends a Meeble Burrows expedition for the whole party.
-----------------------------------
---@type TItem
local itemObject = {}

itemObject.onItemCheck = function(target, item, caster)
    return target:getInstance() and 0 or xi.msg.basic.ITEM_UNABLE_TO_USE
end

itemObject.onItemUse = function(target)
    target:getInstance():complete()
end

return itemObject
