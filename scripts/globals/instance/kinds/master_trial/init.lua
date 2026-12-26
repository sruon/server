-----------------------------------
-- Instance class: Master Trial
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

---@class TInstanceMasterTrial : TInstance
InstanceMasterTrial = InstanceMasterTrial or Instance:extend()

-- Job masters only, says the FFO wiki.
function InstanceMasterTrial:canJoin(player)
    return player:getMainLvl() >= 99 and player:getMod(xi.mod.SUPERIOR_LEVEL) == 5
end
