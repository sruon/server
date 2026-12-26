-----------------------------------
-- Instance class: Ambuscade
--
-- The foes change every month, one set for each volume of the primer. The client only knows those of its month.
-- Levels and rewards: https://wiki.ffo.jp/html/35531.html and https://wiki.ffo.jp/html/35562.html
-- 500 hallmarks and 120 badges were captured on Normal, for four players and with one bonus.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- By slot, then by difficulty, the hardest first. The badges are for each other member of the party.
local volumes =
{
    {
        levels    = { 139, 134, 129, 124, 119 }, -- Capture needed (the first one)
        hallmarks = { 3600, 2400, 1200, 800, 400 },
        gallantry = { 300, 240, 180, 120, 40 },
    },
    {
        levels    = { 129, 124, 119, 114, 109 }, -- Capture needed (the first one)
        hallmarks = { 600, 500, 400, 300, 200 },
        gallantry = { 60, 50, 40, 30, 20 },
    },
}

---@class TInstanceAmbuscade : TInstance
InstanceAmbuscade = InstanceAmbuscade or Instance:extend()

-- The menu numbers every difficulty of every type: 1 to 5 expert, 6 to 10 normal, 11 light.
function InstanceAmbuscade:readOption(player, option)
    local choice = bit.band(option, 0xFFF) - 1
    if math.floor(choice / 5) + 1 == self.slot then
        return { difficulty = choice % 5 + 1 }
    end
end

-- Very easy for a run that a GM starts.
function InstanceAmbuscade:getDifficulty(instance)
    return instance:getSettings().difficulty or 5
end

function InstanceAmbuscade:onCreated(instance, leader)
    instance:getData().bonus = 0
end

function InstanceAmbuscade:onFirstEnter(player, instance)
    player:countdown(instance:getTimeLimit())
end

function InstanceAmbuscade:onMobSpawn(instance, mob)
    mob:setMobLevel(volumes[self.slot].levels[self:getDifficulty(instance)])
end

-- Hallmarks on top of those for the win.
function InstanceAmbuscade:addBonus(instance, amount)
    local data = instance:getData()
    data.bonus = data.bonus + amount

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(zones[player:getZoneID()].text.BONUS_HALLMARKS, amount)
    end
end

-- The primer is only gone after a win.
-- TODO: The Abdhaljs seal triples the badges
-- TODO: The running total of badges is not stored
function InstanceAmbuscade:onComplete(instance)
    local volume     = volumes[self.slot]
    local difficulty = self:getDifficulty(instance)
    local hallmarks  = volume.hallmarks[difficulty] + instance:getData().bonus
    local players    = instance:getChars()
    local gallantry  = volume.gallantry[difficulty] * (#players - 1)

    for _, player in pairs(players) do
        local text = zones[player:getZoneID()].text

        player:addCurrency('current_hallmarks', hallmarks)
        player:addCurrency('total_hallmarks', hallmarks)
        player:messageSpecial(text.HALLMARKS_RECEIVED, hallmarks, player:getCurrency('current_hallmarks'), player:getCurrency('total_hallmarks'))

        if gallantry > 0 then
            player:addCurrency('gallantry', gallantry)
            player:messageSpecial(text.GALLANTRY_RECEIVED, gallantry, player:getCurrency('gallantry'), player:getCurrency('gallantry'))
        end

        player:delKeyItem(self.needs.keyItem)
        player:messageSpecial(text.KEYITEM_LOST, self.needs.keyItem)
    end
end
