-----------------------------------
-- Instance class: Meeble Burrows
-- https://www.bg-wiki.com/ffxi/Category:Meeble_Burrows
--
-- One instance per course, which has a step for each of its expeditions. A run is one of them.
-- Each expedition has three goals, and players leave when they want to. That is the win, once there is a goal.
--
-- goal         What it is about. One of those in goals.lua, which also has the fields that go with each.
-- marks        Research marks for one, two and three goals. The boss of a course only has one goal, so it has a number.
-- hasStrongbox Whether there is something to heal at.
--
-- The YAML has the places of both, handbook_<expedition> and strongbox_<expedition>.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------
local goals = require('scripts/globals/instance/kinds/meeble/goals')
local text  = require('scripts/globals/instance/kinds/meeble/text')
-----------------------------------

local handbookEvent   = 306
local strongboxRange  = 20
local bossMinutesLeft = 5
local maxWorms        = 99

-- BG Wiki: 20% more for each player over three.
local partyBonus = { 1, 1, 1, 1.2, 1.4, 1.6 }

-- One kind of worm in most runs of the captures, sometimes two, and never the third. Capture needed for the chances.
local worms =
{
    { currency = 'tunnel_worm',  chance = 80, min = 3, max = 12 },
    { currency = 'morion_worm',  chance = 30, min = 1, max = 3 },
    { currency = 'phantom_worm', chance = 5,  min = 1, max = 1 },
}

-- Course and expedition the leader registered for.
-- TODO: Burrow Researcher. Until then: !setplayervar <player> MeebleExpedition <course * 10 + expedition>
local function getRegistration(player)
    local registered = player:getCharVar('MeebleExpedition')

    return math.floor(registered / 10), registered % 10
end

---@class TInstanceMeeble : TInstance
InstanceMeeble = InstanceMeeble or Instance:extend()

function InstanceMeeble:getText(zoneId)
    return text
end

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

-- It never ends by itself.
function InstanceMeeble:pickSteps(instance, steps)
    local step = steps[instance:getSettings().variant or 1]
    step.exits = {}

    return { step }
end

local function runGoal(content, hook, instance, ...)
    local step = content:getStep(instance)
    local goal = goals[step.goal]
    if goal[hook] then
        goal[hook](content, instance, step, ...)
    end
end

function InstanceMeeble:onStep(instance, step)
    local data       = instance:getData()
    local expedition = instance:getSettings().variant or 1
    data.reached = 0
    data.count   = 0

    self:scatter(instance, 'Speleological_Handbook', string.format('handbook_%d', expedition))

    if step.hasStrongbox then
        self:scatter(instance, 'Soothing_Strongbox', string.format('strongbox_%d', expedition))
    else
        for _, npc in ipairs(self:findAll(instance, 'Soothing_Strongbox')) do
            npc:setStatus(xi.status.DISAPPEAR)
        end
    end

    runGoal(self, 'onStep', instance)
end

function InstanceMeeble:onFirstEnter(player, instance)
    local step   = self:getStep(instance)
    local counts = step.counts or step.minutes or { 1 }

    player:addTempItem(xi.item.HIATUS_WHISTLE)
    player:messageSpecial(text.TIME_LIMIT, instance:getTimeLimit() / 60)
    player:messageSpecial(text[step.text], counts[1], counts[2], counts[3], step.item)
end

-- An enemy that goes for someone who did nothing to it has found them.
function InstanceMeeble:onMobSpawn(instance, mob)
    if not self:getStep(instance).quiet then
        return
    end

    local function provoke(mobArg)
        mobArg:setLocalVar('isProvoked', 1)
    end

    for _, listener in ipairs({ 'ATTACKED', 'TAKE_DAMAGE', 'MAGIC_TAKE', 'ABILITY_TAKE', 'WEAPONSKILL_TAKE' }) do
        mob:addListener(listener, string.format('MEEBLE_%s', listener), provoke)
    end

    mob:addListener('ENGAGE', 'MEEBLE_FINDS', function(mobArg, target)
        local targeted = target:getTarget()
        if
            mobArg:getLocalVar('isProvoked') == 1 or
            (targeted and targeted:getID() == mobArg:getID())
        then
            return
        end

        self:loseLastGoal(instance)

        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(text.DISCOVERED)
        end
    end)
end

function InstanceMeeble:onMobDefeated(instance, mob)
    runGoal(self, 'onMobDefeated', instance, mob)
end

function InstanceMeeble:onTick(instance, elapsed)
    if self:getStep(instance).noKO then
        for _, player in pairs(instance:getChars()) do
            if player:isDead() then
                self:loseLastGoal(instance)
            end
        end
    end

    runGoal(self, 'onTick', instance, elapsed)

    -- Those who took down the boss of a course do not need a whistle.
    local data = instance:getData()
    if
        self:getStep(instance).goal == 'BOSS' and
        data.reached == 3 and
        instance:getTimeLeft() <= 1
    then
        instance:complete()
    end
end

function InstanceMeeble:onTrigger(player, npc)
    local instance = npc:getInstance()

    if npc:getName() == 'Speleological_Handbook' then
        player:startEvent(handbookEvent, self.clientId, instance:getSettings().variant or 1)
    elseif npc:getName() == 'Soothing_Strongbox' then
        npc:entityAnimationPacket(xi.animationString.OPEN_CRATE_GLOW)
        npc:setUntargetable(true)
        npc:timer(4000, function(npcArg)
            npcArg:setStatus(xi.status.DISAPPEAR)
        end)

        for _, member in pairs(instance:getChars()) do
            if member:isAlive() and member:checkDistance(npc) < strongboxRange then
                member:setHP(member:getMaxHP())
                member:setMP(member:getMaxMP())
            end
        end
    else
        runGoal(self, 'onTrigger', instance, player, npc)
    end
end

-----------------------------------
-- For goals.lua and the scripts
-----------------------------------

-- Reaches a goal, and those before it. The third can be lost for good.
function InstanceMeeble:reachGoal(instance, goal)
    local data = instance:getData()
    if
        goal <= data.reached or
        (goal == 3 and data.isLastLost)
    then
        return
    end

    local step   = self:getStep(instance)
    local isBoss = step.goal == 'BOSS'
    data.reached = goal

    if isBoss then
        instance:setTimeLeft(bossMinutesLeft * 60)
    end

    for _, player in pairs(instance:getChars()) do
        -- Any one of these ends it for the whole party.
        player:addTempItem(xi.item.TERMINUS_WHISTLE)

        if isBoss then
            player:messageSpecial(text.REACHED)
            player:messageSpecial(text.TIME_SET, bossMinutesLeft)
        else
            player:messageSpecial(text.REACHED_UP_TO, goal, step.counts and step.counts[3] or 0)
        end
    end
end

function InstanceMeeble:loseLastGoal(instance)
    local data = instance:getData()
    if data.reached < 3 then
        data.isLastLost = true
    end
end

function InstanceMeeble:setCount(instance, count)
    instance:getData().count = count

    for goal = 3, 1, -1 do
        if count >= self:getStep(instance).counts[goal] then
            self:reachGoal(instance, goal)
        end
    end
end

function InstanceMeeble:addCount(instance, amount)
    self:setCount(instance, instance:getData().count + (amount or 1))
end

-----------------------------------
-- Leaving
-----------------------------------

-- Once for each player, for those who leave with a whistle.
local function pay(content, player, instance)
    local data = instance:getData()
    if data.reached == 0 or player:getLocalVar('isPaid') == 1 then
        return
    end

    player:setLocalVar('isPaid', 1)
    player:setCharVar('MeebleExpedition', 0)

    local step       = content:getStep(instance)
    local isBoss     = step.goal == 'BOSS'
    local base       = isBoss and step.marks or step.marks[data.reached]
    local marks      = math.floor(base * partyBonus[data.players] + 0.5)
    local course     = content.args[2]
    local expedition = instance:getSettings().variant or 1

    player:addCurrency('research_mark', marks)
    player:messageSpecial(isBoss and text.CLEARED or text.CLEARED_UP_TO, course - 1, expedition - 1, marks, data.reached)

    for index, worm in ipairs(worms) do
        local held = player:getCurrency(worm.currency)
        if held < maxWorms and math.randomInt(1, 100) <= worm.chance then
            local count = math.min(math.randomInt(worm.min, worm.max), maxWorms - held)

            player:addCurrency(worm.currency, count)
            player:messageSpecial(text.WORMS_OBTAINED, index - 1, count, held + count, maxWorms)
        end
    end
end

function InstanceMeeble:onCreated(instance, leader)
    instance:getData().players = math.max(leader:getPartySize(), 1)
end

function InstanceMeeble:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        pay(self, player, instance)
    end
end

function InstanceMeeble:onFail(instance)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(text.FAILED)
    end
end

-- With the Hiatus Whistle, while the others go on.
-- TODO: The grimoire, which keeps the progress and gives boons
function InstanceMeeble:onLeave(player, instance)
    if not instance:failed() then
        pay(self, player, instance)
    end
end
