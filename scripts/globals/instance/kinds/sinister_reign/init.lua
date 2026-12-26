-----------------------------------
-- Instance class: Sinister Reign
--
-- Three foes in a row, one of each tier at random, or a single foe. A tier opens for a leader who has beaten all of the one before.
-- https://wiki.ffo.jp/html/34043.html
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- In the order of the client's menu, which counts on from the first. Groups in the YAML have the same names.
local foes =
{
    { name = 'arciela',    tier = 1 },
    { name = 'darrcuiln',  tier = 1 },
    { name = 'ingrid',     tier = 1 },
    { name = 'morimar',    tier = 2 },
    { name = 'rosulatia',  tier = 2 },
    { name = 'teodor',     tier = 2 },
    { name = 'arciela_ii', tier = 3 },
    { name = 'sajjaka',    tier = 3 },
    { name = 'august',     tier = 4 },
}

local allThree  = 854
local firstFoe  = 863
local beatenVar = 'SinisterReign' -- a bit for each foe
local firstBit  = 2               -- of the menu, where the foes begin

-- In three waves the last one can be any of the third or fourth tier.
local wavesByTier = { 1, 2, 3, 3 }

---@class TInstanceSinisterReign : TInstance
InstanceSinisterReign = InstanceSinisterReign or Instance:extend()

local function isOpen(player, index)
    local beaten = player:getCharVar(beatenVar)
    for other, foe in ipairs(foes) do
        if
            foe.tier < foes[index].tier and
            not utils.mask.getBit(beaten, other - 1)
        then
            return false
        end
    end

    return true
end

function InstanceSinisterReign:eventParams(player)
    local hidden = 0
    for index in ipairs(foes) do
        if not isOpen(player, index) then
            hidden = utils.mask.setBit(hidden, firstBit + index - 1, true)
        end
    end

    return { 130, hidden, player:getCharVar(beatenVar), 0, 0, 0, 0, 0 }
end

function InstanceSinisterReign:readOption(player, option)
    local number = bit.band(option, 0xFFF)
    if number == allThree then
        return { foe = 0 }
    end

    local index = number - firstFoe + 1
    if foes[index] and isOpen(player, index) then
        return { foe = index }
    end
end

function InstanceSinisterReign:pickSteps(instance, steps)
    local foe = foes[instance:getSettings().foe]
    if foe then
        return { { name = foe.name, groups = { foe.name } } }
    end

    local waves = { {}, {}, {} }
    for _, candidate in ipairs(foes) do
        table.insert(waves[wavesByTier[candidate.tier]], candidate.name)
    end

    local picked = {}
    for number, names in ipairs(waves) do
        local name = utils.randomEntry(names)
        table.insert(picked, { name = name, groups = { name }, delay = number > 1 and 25 or nil })
    end

    return picked
end

-- Only the foe of a single fight counts.
function InstanceSinisterReign:onComplete(instance)
    local index = instance:getSettings().foe
    if index == 0 then
        instance:release()
        return
    end

    for _, player in pairs(instance:getChars()) do
        player:setCharVar(beatenVar, utils.mask.setBit(player:getCharVar(beatenVar), index - 1, true))
    end
end
