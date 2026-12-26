-----------------------------------
-- Instance class: Delve
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- TODO: The beads are on the planchette. Until then: !setplayervar <player> DelveBeads <one bit for each notorious monster>
local beadsVar = 'DelveBeads'

---@class TInstanceDelve : TInstance
InstanceDelve = InstanceDelve or Instance:extend()

function InstanceDelve:prepare(player, entry)
    entry.settings.beads = player:getCharVar(beadsVar)

    return true
end

-- The first step has a group for each notorious monster. A bead takes one out.
function InstanceDelve:pickSteps(instance, steps)
    for number = #steps[1].groups, 1, -1 do
        if bit.band(instance:getSettings().beads, bit.lshift(1, number - 1)) ~= 0 then
            table.remove(steps[1].groups, number)
        end
    end

    if #steps[1].groups == 0 then
        table.remove(steps, 1)
    end

    return steps
end

function InstanceDelve:onCreated(instance, leader)
    leader:setCharVar(beadsVar, 0)
end
