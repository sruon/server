-----------------------------------
-- Instance entrance: instant
--
-- Nothing to wait for. The leader's event asks for the run, or a trade already did, and it takes them in when it ends.
-----------------------------------
local party = require('scripts/globals/instance/entrances/party')
-----------------------------------

return
{
    onTrigger = function(player, entrance)
        local open = party.findOpen(player, entrance)
        if #open == 0 then
            return false
        end

        player:startEvent(entrance.event, unpack(party.getEventParams(player, open)))
        return true
    end,

    onPicked = function(player, entrance, content, params)
        local text  = zones[player:getZoneID()].text
        local entry = party.newEntry(player, entrance, 0, 0, {})
        if not entry then
            party.setEntry(player, nil)
            player:messageSpecial(text.MEMBER_NO_REQS)
            return
        end

        party.takeIn(player, entry, params, function(isReady)
            if isReady then
                player:startEvent(entrance.event, unpack(params))
            else
                player:messageSpecial(text.AREA_FULL)
            end
        end)
    end,

    -- The client goes on when the last parameter is not zero.
    onEventUpdate = function(player, csid, option, npc, entrance)
        if csid ~= entrance.event then
            return
        end

        local entry = not party.getEntry(player) and party.newEntry(player, entrance, option, 0, {})
        if not entry then
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 0)
            return
        end

        party.takeIn(player, entry, {}, function(isReady)
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, isReady and 1 or 0)
        end)
    end,

    onEventFinish = function(player, csid, option, npc, entrance)
    end,
}
