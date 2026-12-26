-----------------------------------
-- Instance class: Incursion
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- TODO: Grrk-Frut the Charlatan raises it. Until then: !setplayervar <player> IncursionLevel <levels above the first>
local levelVar = 'IncursionLevel'

---@class TInstanceIncursion : TInstance
InstanceIncursion = InstanceIncursion or Instance:extend()

function InstanceIncursion:prepare(player, entry)
    entry.settings.level = player:getCharVar(levelVar)

    return true
end

-- A mob gets its own level when it spawns.
function InstanceIncursion:onStep(instance, step)
    for _, mob in pairs(instance:getMobs()) do
        if mob:isSpawned() then
            mob:setMobLevel(mob:getMainLvl() + instance:getSettings().level)
        end
    end
end
