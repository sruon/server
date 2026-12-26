-----------------------------------
-- Instance class: Sinister Reign
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- The number the client sends for each foe. The first one leaves it to chance, and has three waves.
local random = 854
local foes   =
{
    [864] = 'arciela',
    [865] = 'darrcuiln',
    [866] = 'morimar',
}

---@class TInstanceSinisterReign : TInstance
InstanceSinisterReign = InstanceSinisterReign or Instance:extend()

function InstanceSinisterReign:readOption(player, option)
    local foe = bit.band(option, 0xFFF)
    if foe == random or foes[foe] then
        return { foe = foe }
    end
end

-- TODO: Each wave has its own three foes
function InstanceSinisterReign:pickSteps(instance, steps)
    for _, step in ipairs(steps) do
        if step.name == foes[instance:getSettings().foe] then
            return { step }
        end
    end

    return utils.shuffle(steps)
end
