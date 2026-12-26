-----------------------------------
-- A party on its way in, from the pick to the arrival. What every type of entrance needs for that.
-- Only for the files in this folder, not for instance scripts.
--
-- An entry is kept with the leader, and has:
--   entrance, content, settings, option, members
--   state      picked    A trade said what it is for. The entrance event is up.
--              waiting   The leader applied. Only in a queue.
--              ready     It is their turn.
--              creating  The run was asked for.
--              open      The run is there, and the events that take everyone in are up.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

local party = {}

local maxDistance = 50

party.getEntry = function(player)
    return player:getData().instanceEntry
end

party.setEntry = function(player, entry)
    player:getData().instanceEntry = entry
end

-- The instances a leader can pick from, or the key item that keeps them out. The traded ones only show up for a trade.
party.findOpen = function(player, entrance, isTrade)
    local open = {}
    local missingKeyItem

    for _, content in ipairs(entrance.instances) do
        if content.traded == (isTrade or false) and content:admits(player, true) then
            local allowed, keyItem = content:allows('canRegister', player)
            if allowed then
                table.insert(open, content)
            else
                missingKeyItem = missingKeyItem or keyItem
            end
        end
    end

    return open, missingKeyItem
end

-- Everyone who would go in with the leader. Without them, the message that says why the party can not.
party.findMembers = function(player, content)
    local text    = zones[player:getZoneID()].text
    local group   = content.alliance and player:getAlliance() or player:getParty()
    local members = {}

    for _, member in ipairs(group) do
        if member:getZoneID() == player:getZoneID() then
            if not content:admits(member) then
                return nil, text.MEMBER_NO_REQS
            end

            if member:checkDistance(player) > maxDistance then
                return nil, text.MEMBER_TOO_FAR or text.MEMBER_NO_REQS
            end

            table.insert(members, member:getID())
        end
    end

    if #members < content.minPlayers then
        return nil, text.MEMBER_NO_REQS
    end

    return members
end

-- The settings when this is the instance the option is for, or else nil.
local function readOption(player, content, option, slot, settings)
    if content.clientId > 0 then
        -- The client sends its own number for the instance, and what goes with it above that.
        if content.clientId == bit.band(option, 0xFFF) then
            return { variant = bit.band(bit.rshift(option, 16), 0x3FFF) }
        end
    elseif content.readOption then
        return content:readOption(player, option)
    elseif content.slot == 0 or content.slot == slot then
        return settings
    end
end

local function findPick(player, entrance, option, slot, settings)
    local entry = party.getEntry(player)
    if entry and entry.state == 'picked' then
        return entry.content, entry.settings
    end

    for _, content in ipairs(party.findOpen(player, entrance)) do
        local picked = readOption(player, content, option, slot, settings)
        if picked then
            return content, picked
        end
    end
end

-- Makes an entry of what the leader picked. The slot and the settings are what the entrance type makes of the option.
-- Nil when they can not go, with a message if they were not told yet.
party.newEntry = function(player, entrance, option, slot, settings)
    local content, picked = findPick(player, entrance, option, slot, settings)
    if not content then
        return nil
    end

    local entry =
    {
        entrance = entrance,
        content  = content,
        settings = picked,
        option   = option,
    }

    if not content:allows('prepare', player, entry) then
        return nil
    end

    local members, problem = party.findMembers(player, content)
    if not members then
        return nil, problem
    end

    entry.members = members

    return entry
end

-- Creates the run, or finds one to join. onReady gets the instance, or nil when that did not work.
party.create = function(player, entry, onReady)
    entry.state   = 'creating'
    entry.onReady = onReady

    party.setEntry(player, entry)
    player:createInstance(entry.content.zone, entry.content.name, entry.settings, #entry.members)
end

-- Creates the run and starts the event that takes each member in.
-- leaderStep gets whether that worked, and does what the leader's client waits for.
party.takeIn = function(player, entry, params, leaderStep)
    party.create(player, entry, function(instance)
        if instance then
            for _, memberId in ipairs(entry.members) do
                local member = GetPlayerByID(memberId)
                if member and member:getZoneID() == player:getZoneID() then
                    member:setInstance(instance)

                    if memberId ~= player:getID() then
                        member:startEvent(entry.entrance.member, unpack(params))
                    end
                end
            end
        end

        leaderStep(instance ~= nil)
    end)
end

-- What the entrance event starts with.
party.getEventParams = function(player, open)
    -- Everything a leader can pick here shows in one menu.
    local params = {}
    for _, content in ipairs(open) do
        if content.eventParams then
            return content:eventParams(player)
        end

        for i, value in ipairs(content.args) do
            params[i] = bit.bor(params[i] or 0, value)
        end
    end

    return params
end

return party
