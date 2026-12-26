-----------------------------------
-- Instance class: Odyssey
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

---@class TInstanceOdyssey : TInstance
InstanceOdyssey = InstanceOdyssey or Instance:extend()

function InstanceOdyssey:onFirstEnter(player, instance)
    player:addTempItem(xi.item.MOGLOPHONE)
    player:countdown(instance:getTimeLimit())
end
