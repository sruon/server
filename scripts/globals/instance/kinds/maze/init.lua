-----------------------------------
-- Instance class: Moblin Maze Mongers
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

local tabulas = set{ xi.item.MAZE_TABULA_M01, xi.item.MAZE_TABULA_M02, xi.item.MAZE_TABULA_M03, xi.item.MAZE_TABULA_R01, xi.item.MAZE_TABULA_R02, xi.item.MAZE_TABULA_R03 }

local trialByNumbers = xi.item.MAZE_RUNE_102 - xi.item.MAZE_RUNE_001 + 1

---@class TInstanceMaze : TInstance
InstanceMaze = InstanceMaze or Instance:extend()

-- The tabula decides everything. Its voucher picks the maze, and its runes change it.
function InstanceMaze:readTrade(player, trade)
    local tabula = trade:getItem(0)
    if not tabula or trade:getItemCount() ~= 1 or not tabulas[tabula:getID()] then
        return nil
    end

    local data = tabula:getExData()
    if data.voucher ~= self.slot then
        return nil
    end

    local settings = { runes = #data.runes, trial = 0 }
    for _, rune in ipairs(data.runes) do
        if rune.id == trialByNumbers then
            settings.trial = 1
        end
    end

    return settings, { data.voucher }
end

-- The last floor is only there with Trial by Numbers.
-- TODO: The Rickety Ladder
function InstanceMaze:pickSteps(instance, steps)
    if instance:getSettings().trial ~= 1 then
        table.remove(steps)
    end

    return steps
end
