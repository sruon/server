-----------------------------------
-- Assault: Apkallu Breeding
-- !instance 63 apkallu_breeding
-- Objective: Match the apkallu
-- https://www.bg-wiki.com/ffxi/Apkallu_Breeding
--
-- Eight males are looking for the female whose word goes with theirs. They speak in Morse code: blue goes with sky, and cod with fish.
-- One who was asked walks along slowly, and stops when he is left behind. Rhap Nelhah ends it once there is a couple.
-- TODO: The place of the female who says fish. She was in none of the captures.
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------
local content = InstanceAssault:new()

local events = { asksMale = 103, asksFemale = 104, givesUp = 105 }

local couples    = 8
local leftBehind = 15
local nearEnough = 10

local text =
{
    CANNOT_TAKE = ID.text.APKALLU_OFFSET,
    NO_MORE     = ID.text.APKALLU_OFFSET + 1,
    FOLLOWS     = ID.text.APKALLU_OFFSET + 2,
    MATCH       = ID.text.APKALLU_OFFSET + 3,
    NO_MATCH    = ID.text.APKALLU_OFFSET + 4,
    HAPPY       = ID.text.APKALLU_OFFSET + 5,
    UPSET       = ID.text.APKALLU_OFFSET + 6,
    TOO_FAR     = ID.text.APKALLU_OFFSET + 7,
}

-- The males come first, then the females in the same order.
local function getIndex(npc)
    return npc:getID() - ID.npc.LEBROS_APKALLU
end

local function isMale(npc)
    return getIndex(npc) < couples
end

local function getMale(instance, player)
    local maleId = instance:getData().maleOf[player:getID()]
    return maleId and GetNPCByID(maleId, instance)
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.maleOf  = {}
    data.matched = {}
    data.upset   = {}
    data.homes   = {}
    data.count   = 0

    for _, npc in ipairs(self:findAll(instance, 'Lebros_Apkallu')) do
        if isMale(npc) then
            npc:initNpcAi()
            data.homes[npc:getID()] = npc:getPos()
        end
    end
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    for playerId, maleId in pairs(data.maleOf) do
        local male   = GetNPCByID(maleId, instance)
        local player = GetPlayerByID(playerId)
        if
            player and
            player:getInstance() and
            male:checkDistance(player) < leftBehind
        then
            self:walkAfter(male, player, 3)
        else
            male:clearPath()
        end
    end

    for maleId in pairs(data.upset) do
        if GetNPCByID(maleId, instance):checkDistance(data.homes[maleId]) < 3 then
            data.upset[maleId] = nil
        end
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()
    local index    = getIndex(npc)

    if npc:getName() == 'Rhap_Nelhah' then
        if data.count > 0 and not instance:completed() then
            player:startEvent(events.givesUp)
        else
            npc:showText(npc, ID.text.MATCHMAKER_OFFSET + (instance:completed() and 3 or math.randomInt(0, 2)))
        end

        return
    elseif npc:getName() ~= 'Lebros_Apkallu' then
        return
    end

    if data.matched[npc:getID()] then
        player:messageSpecial(text.HAPPY)
        return
    elseif data.upset[npc:getID()] then
        player:messageSpecial(text.UPSET)
        return
    end

    -- Sky, blue, star, moon, and so on.
    npc:showText(npc, ID.text.APKALLU_CRY_OFFSET + 2 * (index % couples) + (isMale(npc) and 1 or 0))

    local male = getMale(instance, player)
    if isMale(npc) then
        if male and male:getID() == npc:getID() then
            player:messageSpecial(text.FOLLOWS)
        elseif utils.contains(npc:getID(), data.maleOf) then
            player:messageSpecial(text.CANNOT_TAKE)
        elseif male then
            player:messageSpecial(text.NO_MORE)
        else
            player:startEvent(events.asksMale)
        end
    elseif male then
        if male:checkDistance(npc) > nearEnough then
            player:messageSpecial(text.TOO_FAR)
        else
            player:startEvent(events.asksFemale)
        end
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    local data     = instance:getData()
    if option ~= 1 or instance:completed() then
        return
    end

    local male = getMale(instance, player)
    if csid == events.asksMale and not male then
        if not utils.contains(npc:getID(), data.maleOf) then
            data.maleOf[player:getID()] = npc:getID()
        end
    elseif csid == events.asksFemale and male and not data.matched[npc:getID()] then
        data.maleOf[player:getID()] = nil
        male:clearPath()

        if getIndex(npc) - couples == getIndex(male) then
            data.matched[npc:getID()]  = true
            data.matched[male:getID()] = true
            data.count                 = data.count + 1
            player:messageSpecial(text.MATCH)

            if data.count == couples then
                instance:complete()
            end
        else
            local home = data.homes[male:getID()]
            data.upset[male:getID()] = true
            player:messageSpecial(text.NO_MATCH)
            male:pathTo(home.x, home.y, home.z, bit.bor(xi.path.flag.RUN, xi.path.flag.SCRIPT))
        end
    elseif csid == events.givesUp and data.count > 0 then
        npc:showText(npc, ID.text.MATCHMAKER_OFFSET + 3)
        instance:complete()
    end
end

-- 1,500 for one couple in the capture.
function content:getPoints(instance)
    return math.floor((1000 + 500 * instance:getData().count) / 3)
end

return content
