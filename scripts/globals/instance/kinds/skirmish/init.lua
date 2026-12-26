-----------------------------------
-- Instance class: Skirmish
--
-- A script counts something with addProgress(). At the first goal everyone gets the Fenestral Key, which ends the run and leaves
-- each player a coffer. They can also go on to the second goal first. Every fifth of the first goal adds to what the coffers hold.
-- https://wiki.ffo.jp/html/28296.html
--
-- rank         Of the statue segments. The client has a number for each, so each is an instance of its own.
-- map          0 for Rala, 1 for Yorcia, 2 for Cirdas, 3 for Ra'Kaznar.
-- goals        { first, second }. Without a second one, it takes every mob.
-- objectives   Names of the texts that tell the players about them.
-- counts       What the message about the progress counts, as the client numbers them. None when it only says how far along it is.
-- rewards      One for each fifth.
--
-- TODO: What Noetic Ascensions do
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- TODO: The simulacrum has the rank. Until then: !setplayervar <player> SkirmishRank <1 to 5>
local rankVar = 'SkirmishRank'

local firstCoffer    = 2010 -- event of the first coffer, the others follow
local takeAll        = 11
local timeForCoffers = utils.minutes(6)

---@class TInstanceSkirmish : TInstance
---@field rank integer
---@field map integer
---@field goals integer[]
---@field objectives string[]
---@field counts integer?
---@field rewards xi.item[]
InstanceSkirmish = InstanceSkirmish or Instance:extend()

---@enum xi.skirmishCount
InstanceSkirmish.count =
{
    ENEMIES            = 0,
    NOTORIOUS_MONSTERS = 1,
    FRAGMENTS          = 2,
}

local function getText(instance)
    return zones[instance:getZone():getID()].text
end

local function messageAll(instance, ...)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(...)
    end
end

local function getSecondGoal(content, instance)
    return content.goals[2] or #instance:getMobs()
end

function InstanceSkirmish:canRegister(player)
    return player:getCharVar(rankVar) == self.rank
end

function InstanceSkirmish:eventParams(player)
    return { self.map, 1, player:getCharVar(rankVar), 1, 0, 0, 1, 65536 }
end

function InstanceSkirmish:onCreated(instance, leader)
    local data = instance:getData()
    data.progress = 0
    data.rewards  = {}
end

function InstanceSkirmish:onFirstEnter(player, instance)
    player:messageSpecial(getText(instance)[self.objectives[1]], self.goals[1])
end

local function addReward(content, instance, fifth)
    local data = instance:getData()
    table.insert(data.rewards, content.rewards[fifth])

    messageAll(instance, getText(instance).OBJECTIVE_COMPLETION, fifth * 20)
    messageAll(instance, getText(instance).SPOILS_OF_PRIMARY)
end

function InstanceSkirmish:addProgress(instance, amount)
    local text       = getText(instance)
    local data       = instance:getData()
    local first      = self.goals[1]
    local second     = getSecondGoal(self, instance)
    local fifths     = math.floor(math.min(data.progress, first) * 5 / first)
    local wasAtFirst = data.progress >= first

    data.progress = math.min(data.progress + amount, second)

    if self.counts then
        messageAll(instance, text.NUMBER_OF_NUMBER, data.progress, wasAtFirst and second or first, self.counts)
    end

    for fifth = fifths + 1, math.floor(math.min(data.progress, first) * 5 / first) do
        addReward(self, instance, fifth)
    end

    if data.progress >= second then
        messageAll(instance, text.SECONDARY_ACCOMPLISHED)
    end

    if
        wasAtFirst or
        data.progress < first
    then
        return
    end

    data.isKeyReady = true
    for _, player in pairs(instance:getChars()) do
        player:addTempItem(xi.item.FENESTRAL_KEY)
        player:messageSpecial(text.DRAW_UPON_THE_POWER, xi.item.FENESTRAL_KEY)
        player:messageSpecial(text.NEW_OBJECTIVE)
        player:messageSpecial(text[self.objectives[2]], second)
    end
end

-- The Fenestral Key asks. A player may still have one from an earlier run.
function InstanceSkirmish:canUseKey(instance)
    return instance:getData().isKeyReady and not instance:completed()
end

local function getCofferParams(items, taken)
    local params = { 0, 0, 0, 0, 0, 0, 0, 0 }
    for index, itemId in ipairs(items) do
        local param = math.floor((index - 1) / 2) + 1

        params[param] = params[param] + bit.lshift(itemId, (index - 1) % 2 * 16)
        if not taken[index] then
            params[7] = utils.mask.setBit(params[7], index - 1, true)
        end
    end

    params[8] = params[7] == 0 and 1 or 0

    return params
end

function InstanceSkirmish:onComplete(instance)
    local data   = instance:getData()
    local offset = zones[instance:getZone():getID()].npc.TREASURE_COFFER_OFFSET

    data.taken = {}

    for index, player in ipairs(instance:getChars()) do
        local coffer = GetNPCByID(offset + index - 1, instance)

        coffer:setLocalVar('owner', player:getID())
        coffer:setPos(player:getPos())
        coffer:setStatus(xi.status.NORMAL)

        data.taken[player:getID()] = {}
    end

    instance:setTimeLeft(timeForCoffers)
end

function InstanceSkirmish:onTrigger(player, npc)
    local data = npc:getInstance():getData()
    if
        npc:getName() == 'Treasure_Coffer' and
        npc:getLocalVar('owner') == player:getID()
    then
        local index = npc:getID() - zones[player:getZoneID()].npc.TREASURE_COFFER_OFFSET

        player:startEvent(firstCoffer + index, unpack(getCofferParams(data.rewards, data.taken[player:getID()])))
    end
end

function InstanceSkirmish:onEventUpdate(player, csid, option, npc)
    local data  = player:getInstance():getData()
    local taken = data.taken and data.taken[player:getID()]
    if
        not taken or
        csid < firstCoffer or
        csid >= firstCoffer + 6
    then
        return
    end

    for index, itemId in ipairs(data.rewards) do
        if
            not taken[index] and
            (option == index or option == takeAll) and
            npcUtil.giveItem(player, itemId)
        then
            taken[index] = true
        end
    end

    player:updateEvent(unpack(getCofferParams(data.rewards, taken)))
end
