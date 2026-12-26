-----------------------------------
-- Instance class: Skirmish
-- BG Wiki: the torso decides how long it is, 15 minutes and 10 more for each tier.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- TODO: The simulacrum has the tier. Until then: !setplayervar <player> SkirmishTier <1 to 5>
local tierVar = 'SkirmishTier'

---@class TInstanceSkirmish : TInstance
InstanceSkirmish = InstanceSkirmish or Instance:extend()

function InstanceSkirmish:prepare(player, entry)
    entry.settings.tier = utils.clamp(player:getCharVar(tierVar), 1, 5)

    return true
end

function InstanceSkirmish:onCreated(instance, leader)
    instance:setTimeLeft((15 + 10 * (instance:getSettings().tier - 1)) * 60)
end
