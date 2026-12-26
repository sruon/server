-----------------------------------
-- Instance class: Meeble Burrows
-- One instance per course, which has a step for each of its expeditions, up to six.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- Course and expedition the leader registered for.
-- TODO: Burrow Researcher. Until then: !setplayervar <player> MeebleExpedition <course * 10 + expedition>
local function getRegistration(player)
    local registered = player:getCharVar('MeebleExpedition')

    return math.floor(registered / 10), registered % 10
end

---@class TInstanceMeeble : TInstance
InstanceMeeble = InstanceMeeble or Instance:extend()

function InstanceMeeble:canRegister(player)
    local course = getRegistration(player)

    return course == self.args[2]
end

-- The Burrow Researcher registers the expedition, Utrig only confirms it.
function InstanceMeeble:eventParams(player)
    local course, expedition = getRegistration(player)

    return { player:getZoneID(), course, expedition, 0, 0, 76, 0, 0 }
end

-- The option repeats what the event was started with.
function InstanceMeeble:prepare(player, entry)
    local _, expedition = getRegistration(player)

    return entry.settings.variant == expedition
end

-- TODO: Goals. Until then, all expeditions are about defeating everything.
function InstanceMeeble:pickSteps(instance, steps)
    return { steps[instance:getSettings().variant] }
end

function InstanceMeeble:onFirstEnter(player, instance)
    player:addTempItem(xi.item.HIATUS_WHISTLE)
end

-- Any one of these ends it for the whole party.
function InstanceMeeble:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        player:addTempItem(xi.item.TERMINUS_WHISTLE)
    end
end

-- BG Wiki: it only counts for those who leave with a whistle.
-- TODO: Research marks and the grimoire
function InstanceMeeble:onLeave(player, instance)
    if instance:completed() then
        player:setCharVar('MeebleExpedition', 0)
    end
end
