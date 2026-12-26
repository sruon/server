-----------------------------------
-- Instance class: Ambuscade
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

local veryEasy = 5

-- Tables organised by difficulty (VE, E, N, D, VD)
local intenseHallmarks = { 200, 600, 1200, 2400, 3600 }
-- local regularHallmarks = { 100, 150,  200,  250,  300 }

-- Gallantry is later multiplied by the size of your party
local intenseGallantry = { 20, 80, 180, 240, 300 }
-- local regularGallantry = { 10, 15,  20,  25,  30 }

---@class TInstanceAmbuscade : TInstance
InstanceAmbuscade = InstanceAmbuscade or Instance:extend()

-- The menu numbers every difficulty of every type: 1 to 5 intense, 6 to 10 regular, 11 light.
function InstanceAmbuscade:readOption(player, option)
    local choice = bit.band(option, 0xFFF) - 1
    if math.floor(choice / 5) + 1 == self.slot then
        return { difficulty = choice % 5 + 1 }
    end
end

-- TODO: The other difficulties
function InstanceAmbuscade:prepare(player, entry)
    return entry.settings.difficulty == veryEasy
end

function InstanceAmbuscade:onComplete(instance)
    local chars    = instance:getChars()
    local numChars = #chars
    local difficulty = 1 -- TODO
    --local version = 1 -- 1: Intense, 2: Regular -- TODO
    for _, player in pairs(chars) do
        -- Hallmarks -- TODO: Message
        local hallmarksEarned = intenseHallmarks[difficulty] * numChars
        player:addCurrency('current_hallmarks', hallmarksEarned)

        -- Total Hallmarks -- TODO: Message
        player:addCurrency('total_hallmarks', hallmarksEarned)

        -- Gallantry -- TODO: Message
        if numChars > 1 then
            local multiplier = numChars - 1
            player:addCurrency('gallantry', intenseGallantry[difficulty] * multiplier)
        end

        -- Remove KI
        -- TODO: Message
        if difficulty == 1 then
            player:delKeyItem(xi.keyItem.AMBUSCADE_PRIMER_VOLUME_ONE)
        elseif difficulty == 2 then
            player:delKeyItem(xi.keyItem.AMBUSCADE_PRIMER_VOLUME_TWO)
        end

        -- TODO: Remove Abdhaljs Seal
        --v:delStatusEffect(xi.effect.ABDHALJS_SEAL)
    end
end
