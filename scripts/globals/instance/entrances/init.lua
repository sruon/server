-----------------------------------
-- The NPCs that lead to an instance.
--
-- They need no script. The engine calls these for an NPC that instances.yaml has as an entrance.
-- How the party gets in is the entrance's type, scripts/globals/instance/entrances/<type>.lua.
-----------------------------------
local party = require('scripts/globals/instance/entrances/party')
-----------------------------------
xi = xi or {}
xi.instance = xi.instance or {}
-----------------------------------

local types =
{
    instant = require('scripts/globals/instance/entrances/instant'),
    menu    = require('scripts/globals/instance/entrances/menu'),
    queue   = require('scripts/globals/instance/entrances/queue'),
}

local function messageClosed(player, entrance)
    local message = zones[player:getZoneID()].text[string.upper(entrance.closed)]
    if message then
        player:messageSpecial(message)
    end
end

xi.instance.onTrigger = function(player, npc)
    local entrance = GetInstanceEntrance(npc)
    if not types[entrance.type].onTrigger(player, entrance) then
        messageClosed(player, entrance)
    end
end

xi.instance.onTrade = function(player, npc, trade)
    local entrance   = GetInstanceEntrance(npc)
    local takesTrade = false
    for _, content in ipairs(entrance.instances) do
        takesTrade = takesTrade or content.traded
    end

    local entry = party.getEntry(player)
    if not takesTrade or entry and entry.state ~= 'picked' then
        return
    end

    for _, content in ipairs(party.findOpen(player, entrance, true)) do
        local settings, params = content:readTrade(player, trade)
        if settings then
            local members, problem = party.findMembers(player, content)
            if not members then
                player:messageSpecial(problem)
                return
            end

            player:confirmTrade()
            party.setEntry(player, { state = 'picked', content = content, settings = settings })
            types[entrance.type].onPicked(player, entrance, content, params)
            return
        end
    end

    messageClosed(player, entrance)
end

xi.instance.onEventUpdate = function(player, csid, option, npc)
    local entrance = GetInstanceEntrance(npc)
    if entrance then
        types[entrance.type].onEventUpdate(player, csid, option, npc, entrance)
    end
end

xi.instance.onEventFinish = function(player, csid, option, npc)
    local entrance = GetInstanceEntrance(npc)
    if entrance then
        types[entrance.type].onEventFinish(player, csid, option, npc, entrance)
    end
end

-- The engine calls this when a request is done. The instance is nil when it could not be created.
xi.instance.onInstanceReady = function(player, instance)
    local entry = party.getEntry(player)
    if entry and entry.onReady then
        party.setEntry(player, nil)
        entry.onReady(instance)
        return
    end

    if not instance then
        return
    end

    -- A script asked for it, there is nothing to wait for.
    for _, member in ipairs(player:getParty()) do
        if member:getZoneID() == player:getZoneID() then
            member:setInstance(instance)
            member:setPos(0, 0, 0, 0, instance:getZone():getID())
        end
    end
end

-- For runs that begin without an entrance. onReady gets the instance, or nil when that did not work.
xi.instance.createFor = function(player, zoneId, name, onReady)
    party.setEntry(player, { state = 'creating', onReady = onReady })
    player:createInstance(zoneId, name)
end
