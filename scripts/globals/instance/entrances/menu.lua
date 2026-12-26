-----------------------------------
-- Instance entrance: menu
--
-- The leader picks in the entrance event, which waits until the run is there. When it ends, everyone goes in.
-----------------------------------
local party = require('scripts/globals/instance/entrances/party')
-----------------------------------

-- What the registration packet (0x0BF) tells the client.
local registration =
{
    REFUSED  = 1,
    FAILED   = 3,
    ENTERING = 4,
}

-- What entrances with a ready_status hear when they ask. The YAML has the one that lets them in.
-- The one for waiting is three above it: 11 and 14 in Alzadaal Undersea Ruins, 8 and 11 in Sauromugue Champaign.
local answer =
{
    ACCEPTED = 1,
    REFUSED  = 3,
}

local waitingOffset = 3

local function getParams(player, entrance, open)
    if
        not open[1] or
        open[1].eventParams or
        open[1].slot == 0
    then
        return party.getEventParams(player, open)
    end

    -- The menu hides every option whose bit is set.
    local hidden  = bit.bnot(1)
    local mission = 0
    local level   = 0

    for _, content in ipairs(open) do
        hidden = bit.band(hidden, bit.bnot(bit.lshift(1, content.slot)))

        -- The first option is always the player's assault orders.
        if content.slot == 1 then
            mission = player:getCurrentAssault()
            level   = content.assault and content.assault.suggestedLevel or 0
        end
    end

    return { mission, hidden, 0, level, entrance.area, 1 }
end

local function answerPoll(player, entrance, status)
    local params = getParams(player, entrance, party.findOpen(player, entrance))

    for i = 1, 7 do
        params[i] = params[i] or 0
    end

    params[8] = status
    player:updateEvent(unpack(params))
end

local function refuse(player, npc, entrance)
    if entrance.readyStatus then
        answerPoll(player, entrance, answer.REFUSED)
    else
        player:instanceEntry(npc, registration.REFUSED)
    end
end

-- The run is there, or could not be created.
local function onReady(player, entry, instance)
    local entrance = entry.entrance

    -- Without the entrance event to finish, nobody goes in and the empty run ends by itself.
    local npc = player:isInEvent() and player:getEventTarget() or nil
    if entry.isCancelled or not npc or not GetInstanceEntrance(npc) then
        return
    end

    entry.onReady = nil
    party.setEntry(player, entry)

    if not instance then
        entry.state  = 'open'
        entry.status = answer.REFUSED
        player:messageText(player, zones[player:getZoneID()].text.CANNOT_ENTER, false)

        if not entrance.readyStatus then
            player:instanceEntry(npc, registration.FAILED)
        end

        return
    end

    entry.state     = 'open'
    entry.isCreated = true
    entry.status    = entrance.readyStatus

    for _, memberId in ipairs(entry.members) do
        local member = GetPlayerByID(memberId)
        if member and member:getZoneID() == player:getZoneID() then
            member:setInstance(instance)

            if memberId ~= player:getID() then
                member:release()
                member:startEvent(entrance.member, entrance.area)
                member:instanceEntry(npc, registration.ENTERING)
            end

            -- The leader's event takes everyone in. If their client never finishes it, the party would be stuck on a black screen.
            member:timer(35000, function(memberArg)
                if memberArg:getInstance() then
                    memberArg:setPos(0, 0, 0, 0, entry.content.zone)
                end
            end)
        end
    end

    if not entrance.readyStatus then
        player:instanceEntry(npc, registration.ENTERING)
    end
end

return
{
    onTrigger = function(player, entrance)
        -- They left the event while their run was being created.
        local entry = party.getEntry(player)
        if entry and entry.state == 'creating' then
            return true
        end

        party.setEntry(player, nil)

        local open, missingKeyItem = party.findOpen(player, entrance)
        if #open > 0 then
            player:startEvent(entrance.event, unpack(getParams(player, entrance, open)))
            return true
        end

        if missingKeyItem then
            player:messageSpecial(zones[player:getZoneID()].text.MISSING_KEY_ITEM, missingKeyItem)
            return true
        end

        return false
    end,

    onPicked = function(player, entrance, content, params)
        player:startEvent(entrance.event, unpack(params or getParams(player, entrance, { content })))
    end,

    onEventUpdate = function(player, csid, option, npc, entrance)
        if csid ~= entrance.event then
            return
        end

        -- The client is asking how its request is doing.
        local current = party.getEntry(player)
        if current and current.state ~= 'picked' then
            if entrance.readyStatus then
                answerPoll(player, entrance, current.status)
            end

            return
        end

        -- The menu sends the option that was picked above the first 18 bits.
        local slot           = bit.band(bit.rshift(option, 18), 0xF)
        local entry, problem = party.newEntry(player, entrance, option, slot, {})
        if not entry then
            if problem then
                player:messageText(npc, problem, false)
            end

            refuse(player, npc, entrance)
            return
        end

        entry.status = (entrance.readyStatus or 0) + waitingOffset

        party.create(player, entry, function(instance)
            onReady(player, entry, instance)
        end)

        if entrance.readyStatus then
            answerPoll(player, entrance, answer.ACCEPTED)
        end
    end,

    onEventFinish = function(player, csid, option, npc, entrance)
        local entry = party.getEntry(player)
        if not entry or csid ~= entrance.event then
            return
        end

        if entry.state == 'creating' then
            entry.isCancelled = true
            return
        end

        party.setEntry(player, nil)

        for _, memberId in ipairs(entry.members or {}) do
            local member = GetPlayerByID(memberId)
            if member and member:getZoneID() == player:getZoneID() then
                if entry.isCreated and option == entrance.confirm then
                    member:setPos(0, 0, 0, 0, entry.content.zone)
                else
                    member:setInstance(nil)
                end
            end
        end
    end,
}
