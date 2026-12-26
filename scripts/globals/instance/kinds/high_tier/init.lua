-----------------------------------
-- Instance class: High-Tier Mission Battlefield
--
-- The ones entered from a Veridical Conflux. Not the ones in a normal battlefield zone.
-- Time limits and the shard are from 2033 captured entries through Selbina.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- The client always offers all five difficulties. Only this one was captured.
local veryEasy = 5

-- How long winners can stay for the treasure.
local timeAfterWin = 360

---@class TInstanceHighTier : TInstance
InstanceHighTier = InstanceHighTier or Instance:extend()

function InstanceHighTier:prepare(player, entry)
    return entry.settings.difficulty == veryEasy
end

function InstanceHighTier:onFirstEnter(player, instance)
    player:addTempItem(xi.item.VERIDICAL_CONFLUX_SHARD)
    player:countdown(instance:getTimeLimit())
end

-- Players leave with their shard, or when the time is up.
function InstanceHighTier:onComplete(instance)
    instance:setTimeLeft(timeAfterWin)

    for _, player in pairs(instance:getChars()) do
        player:countdown(timeAfterWin)
    end
end
