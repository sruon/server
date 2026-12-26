-----------------------------------
-- ID: 5992
-- Fenestral Key
-- Ends a Skirmish and brings up a coffer for each player
-----------------------------------
---@type TItem
local itemObject = {}

itemObject.onItemCheck = function(target, item, caster)
    local instance = target:getInstance()
    if
        instance and
        InstanceSkirmish:canUseKey(instance)
    then
        return 0
    end

    return xi.msg.basic.ITEM_UNABLE_TO_USE_2
end

itemObject.onItemUse = function(target)
    target:getInstance():complete()
end

return itemObject
