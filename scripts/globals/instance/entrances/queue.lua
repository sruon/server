-----------------------------------
-- Instance entrance: queue
--
-- The leader applies, gets a number and waits, then the party goes in.
-- Selbina, Rabao, Mhaura, Reisenjima, Kamihr Drifts and the starting cities have the same client events for it, under their own ids.
-- Retail has a real queue. Here there is always room, so the wait is short and the run is created when it is over.
-----------------------------------
local party = require('scripts/globals/instance/entrances/party')
-----------------------------------

-- The shortest wait in 2033 captured party.
local preparationTime = 5000

-- How long the leader has to walk in, from a capture of Reisenjima and from BG Wiki on Ambuscade.
local timeToEnter = 180000

local autoTransportVar = 'InstanceAutoTransport'

-- What the client sends for "Toggle auto-transport". Reisenjima has the second one.
local toggles = set{ bit.lshift(1, 24), bit.lshift(100, 24) }

local lastNumber = 0

-- Bits of the option: the choice in the menu, and the difficulty.
local function getChoice(option)
    return bit.band(option, 0xFFF), bit.band(bit.rshift(option, 14), 7)
end

-- Someone may have left, or lost what they need, since the leader applied.
local function isComplete(player, entry)
    for _, memberId in ipairs(entry.members) do
        local member = GetPlayerByID(memberId)
        if
            not member or
            member:getZoneID() ~= player:getZoneID() or
            not entry.content:admits(member)
        then
            return false
        end
    end

    return true
end

-- Takes the party in. The leader is in the enter event, unless auto-transport took them.
local function admit(player, entry)
    local text               = zones[player:getZoneID()].text
    local isWalking          = player:isInEvent()
    local choice, difficulty = getChoice(entry.option)

    if not isComplete(player, entry) then
        party.setEntry(player, nil)
        player:messageSpecial(text.MEMBER_NO_REQS)

        if isWalking then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 1)
        end

        return
    end

    party.takeIn(player, entry, { choice, 0, difficulty }, function(isReady)
        if not isReady then
            player:messageSpecial(text.AREA_FULL)
        end

        if isWalking then
            player:updateEvent(choice, 0, difficulty, 0, 0, 0, 0, isReady and 0 or 1)
        elseif isReady then
            player:startEvent(entry.entrance.member, choice, 0, difficulty)
        end
    end)
end

local function onTurn(player, entry)
    if
        player:getCharVar(autoTransportVar) == 1 and
        not player:isInEvent()
    then
        admit(player, entry)
        return
    end

    entry.state = 'ready'
    player:messageSpecial(zones[player:getZoneID()].text.BATTLE_COMMENCES, GetSystemTime() + timeToEnter / 1000 - xi.time.VANADIEL_EPOCH, 50)

    player:timer(timeToEnter, function(playerArg)
        if party.getEntry(playerArg) == entry and entry.state == 'ready' then
            party.setEntry(playerArg, nil)
        end
    end)
end

local function apply(player, option, entrance)
    local text               = zones[player:getZoneID()].text
    local choice, difficulty = getChoice(option)

    local entry = party.newEntry(player, entrance, option, choice, { difficulty = difficulty })
    if not entry then
        player:messageSpecial(text.MEMBER_NO_REQS)
        player:updateEvent(choice, player:getZoneID(), difficulty, 0, 0, 0, 0, 1)
        return
    end

    lastNumber  = lastNumber % 999 + 1
    entry.state = 'waiting'
    party.setEntry(player, entry)

    player:messageSpecial(text.APPLIED_TO_ENTER, choice, player:getZoneID(), difficulty, lastNumber)
    player:messageSpecial(text.WAIT_FOR_BATTLEFIELD, choice, player:getZoneID(), difficulty, lastNumber)
    player:updateEvent(choice, player:getZoneID(), difficulty, lastNumber, 6 - #entry.members, player:getCharVar(autoTransportVar), entry.content.zone, 0)

    player:timer(preparationTime, function(playerArg)
        if party.getEntry(playerArg) == entry then
            onTurn(playerArg, entry)
        end
    end)
end

return
{
    onTrigger = function(player, entrance)
        local entry = party.getEntry(player)
        if entry then
            if entry.state == 'ready' and entry.entrance.name == entrance.name then
                local choice, difficulty = getChoice(entry.option)
                player:startEvent(entrance.enter, choice, 0, difficulty)
            else
                player:messageSpecial(zones[player:getZoneID()].text.INSTANCE_BEING_SET_UP)
            end

            return true
        end

        local open = party.findOpen(player, entrance)
        if #open == 0 then
            return false
        end

        -- The menu hides every choice whose bit is set.
        local hidden = bit.lshift(bit.lshift(1, entrance.options) - 1, 1)
        local size   = 6 - player:getPartySize()
        for _, content in ipairs(open) do
            hidden = bit.band(hidden, bit.bnot(bit.lshift(1, content.slot)))

            -- The client works out by itself how many alter egos there is room for.
            if content.alliance then
                size = bit.bor(player:getAllianceSize(), bit.lshift(player:getPartySize(), 8))
            end
        end

        player:startEvent(entrance.event, hidden, entrance.levels[1] or 0, entrance.levels[2] or 0, lastNumber, size, player:getCharVar(autoTransportVar), open[1].zone, 0)
        return true
    end,

    onEventUpdate = function(player, csid, option, npc, entrance)
        local entry = party.getEntry(player)

        if csid == entrance.event and not entry then
            apply(player, option, entrance)
        elseif csid == entrance.enter then
            if entry and entry.state == 'ready' then
                admit(player, entry)
            else
                player:updateEvent(0, 0, 0, 0, 0, 0, 0, 1)
            end
        end
    end,

    onEventFinish = function(player, csid, option, npc, entrance)
        if csid ~= entrance.event or not toggles[option] then
            return
        end

        local isOn = 1 - player:getCharVar(autoTransportVar)
        player:setCharVar(autoTransportVar, isOn)
        player:messageSpecial(zones[player:getZoneID()].text.AUTO_TRANSPORT, isOn)
    end,
}
