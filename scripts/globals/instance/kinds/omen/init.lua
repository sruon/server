-----------------------------------
-- Instance class: Omen
--
-- Each floor has an objective. Once it is met, a light appears that leads on.
-- Floors with ordinary foes have charges as well, see charges.lua.
-- From captures of runs with 1 to 15 players, and the FFO wiki.
--
-- Fields of a step, besides the usual ones:
--
-- floor     What the event that takes everyone there knows it by. The stage is what the light knows it by.
-- foe       The message for the one foe of the floor, and its number in it. Without it, the objective is one of those below.
-- charges   How many the floor has.
-- time      Seconds for them.
-- arrival   The warp in the YAML that the event takes everyone to.
-- light     The warp in the YAML where the light appears.
-- merit     How much the objective is worth, see addMerit().
-----------------------------------
require('scripts/globals/instance/base')
local charges = require('scripts/globals/instance/kinds/omen/charges')
-----------------------------------
local ID = zones[xi.zone.REISENJIMA_HENGE]
-----------------------------------

---@class TInstanceOmen : TInstance
InstanceOmen = InstanceOmen or Instance:extend()

InstanceOmen.warpFields = { 'arrival', 'light' }

local event =
{
    LIGHT = 1000,
    WARP  = 1001,
    LEAVE = 10000,
}

local escape   = 9
local reminder = 60

-- The server does not say how it hands out the cards. This is the estimate of the FFO wiki: one for every 100.
local meritVar    = 'OmenMerit'
local cardCost    = 100
local chargeMerit = 5

local function getLight(instance)
    return GetNPCByID(ID.npc.ETHEREAL_INGRESS, instance)
end

-- A card for the job they are here with. They get it dead or alive.
local function addMerit(instance, amount)
    for _, player in pairs(instance:getChars()) do
        local merit = player:getCharVar(meritVar) + amount
        local card  = xi.item.PARAGON_WARRIOR_CARD + player:getMainJob() - 1

        if merit >= cardCost and npcUtil.giveItem(player, card) then
            merit = merit - cardCost
        end

        player:setCharVar(meritVar, merit)
    end
end

local function findMobs(content, instance, prefix)
    local mobIds = {}
    for _, mobId in ipairs(content:getStepMobs(instance)) do
        if string.find(GetMobByID(mobId, instance):getName(), prefix) then
            table.insert(mobIds, mobId)
        end
    end

    return mobIds
end

-- What a floor with ordinary foes can ask for. Each returns the message, its number, and the goal.
local objectives =
{
    TRANSCENDED = function(content, instance)
        return ID.text.VANQUISH_TRANSCENDED, 0, content:areDown(findMobs(content, instance, '^Transcended'))
    end,

    -- Between 57% and all of them in ten captures.
    SWEETWATER = function(content, instance)
        local mobIds = findMobs(content, instance, '^Sweetwater')
        local count  = math.randomInt(math.ceil(#mobIds / 2), #mobIds)

        return ID.text.VANQUISH_SWEETWATER, count, content:areDown(mobIds, count)
    end,

    SPECIFIC = function(content, instance)
        return ID.text.VANQUISH_SPECIFIC, 0, content:areDown({ utils.randomEntry(content:getStepMobs(instance)) })
    end,

    ALL = function(content, instance)
        return ID.text.VANQUISH_ALL, 0, content:areDown(content:getStepMobs(instance))
    end,

    NOTHING = function(content, instance)
        return ID.text.LIGHT_SHALL_COME, 0, function()
            return true
        end
    end,
}

local objectiveNames = { 'TRANSCENDED', 'SWEETWATER', 'SPECIFIC', 'ALL', 'NOTHING' }

local function announceObjective(player, instance)
    local objective = instance:getData().objective

    player:messageSpecial(ID.text.OBEY)
    player:messageSpecial(objective.message, objective.number)
end

function InstanceOmen:onCreated(instance, leader)
    getLight(instance):addListener('ON_TRIGGER', 'LIGHT_TRIGGER', function(player)
        player:startEvent(event.LIGHT, instance:getStage())
    end)
end

function InstanceOmen:onFirstEnter(player, instance)
    player:addTempItem(xi.item.REISENJIMA_CAGE)
    player:countdown(instance:getTimeLeft())
    charges.watchPlayer(player)
    announceObjective(player, instance)
end

function InstanceOmen:onStep(instance, step)
    local data = instance:getData()

    getLight(instance):setStatus(xi.status.DISAPPEAR)
    data.secondsHere = 0

    charges.prepare(instance, step.charges or 0, step.time, function()
        addMerit(instance, chargeMerit)
    end)

    if step.foe then
        data.objective = { message = step.foe[1], number = step.foe[2] }
    else
        local message, number, goal = objectives[utils.randomEntry(objectiveNames)](self, instance)
        data.objective = { message = message, number = number }
        self:setGoal(instance, goal)
    end

    for _, mobId in ipairs(self:getStepMobs(instance)) do
        local mob = GetMobByID(mobId, instance)

        charges.watchMob(mob)
        mob:addListener('DEATH', 'OMEN_KILL', function(mobArg)
            -- TODO: 666 leads to a floor with treasure
            local omens = math.randomInt(0, 999)
            for _, player in pairs(instance:getChars()) do
                player:messageSpecial(ID.text.OMENS_FROM_YOUR_FOES, omens)
            end

            if step.killMerit then
                addMerit(instance, step.killMerit)
            end
        end)
    end

    if step.floor then
        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(ID.text.STAY_EXTENDED, step.addedTime / 60)
            player:startEvent(event.WARP, step.floor)
        end
    end
end

function InstanceOmen:onTick(instance, elapsed)
    local data = instance:getData()

    charges.tick(instance)

    data.secondsHere = data.secondsHere + 1
    if
        data.secondsHere % reminder == 0 and
        not self:isStepDone(instance)
    then
        for _, player in pairs(instance:getChars()) do
            announceObjective(player, instance)
        end
    end
end

function InstanceOmen:onStepDone(instance, step)
    local light = getLight(instance)

    light:setPos(instance:getWarp(step.light))
    light:setStatus(xi.status.NORMAL)

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.LIGHT_FLARES_UP)
    end

    addMerit(instance, step.merit)

    if not next(step.exits) then
        instance:complete()
    end
end

function InstanceOmen:onEventUpdate(player, csid, option, npc)
    if csid == event.WARP then
        return self:warpTo(player, self:getStep(player:getInstance()).arrival)
    end
end

function InstanceOmen:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()

    if csid == event.WARP then
        announceObjective(player, instance)
    elseif csid ~= event.LIGHT then
        return
    elseif instance:completed() and option == escape then
        player:startEvent(event.LEAVE, 0, 0, 0, 0, 0, 0, 0, 1)
    elseif self:isStepDone(instance) then
        self:takeExit(instance, option)
    end
end
