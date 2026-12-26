-----------------------------------
-- Mining and harvesting with the temporary tools of an assault.
-- The script says what turns up, and gets it in onFound(player, npc, find).
--
-- tool        The temporary item it takes.
-- emote       What the player does.
-- needsTool   The message without the tool. This one,
-- nothing     this one for finding nothing,
-- breaks      and this one when the tool breaks are ids of the zone's text.
-- places      The places in the YAML the points move around.
-- finds       What turns up, with weights. NOTHING is one of them.
-----------------------------------
require('scripts/globals/instance/kinds/assault/init')
-----------------------------------

local secondsEach = 5
local breakChance = 3
local triesMin    = 5
local triesMax    = 9

local function pick(finds)
    local total = 0
    for _, weight in pairs(finds) do
        total = total + weight
    end

    local roll = math.randomInt(1, total)
    for find, weight in pairs(finds) do
        roll = roll - weight
        if roll <= 0 then
            return find
        end
    end
end

-- A point is used up after a while, and turns up where there is none yet.
local function move(npc, places)
    local instance = npc:getInstance()
    for _, place in ipairs(utils.shuffle(instance:getPlaces(places))) do
        local isFree = true
        for _, other in pairs(instance:getNpcs()) do
            if
                other:getName() == npc:getName() and
                other:checkDistance(place.x, place.y, place.z) < 1
            then
                isFree = false
            end
        end

        if isFree then
            npc:setPos(place)
            npc:setLocalVar('tries', 0)
            return
        end
    end
end

function InstanceAssault:gather(player, npc, options)
    local text = zones[player:getZoneID()].text

    if player:checkDistance(npc) > 3 then
        player:messageSpecial(text.MOVE_CLOSER)
        return
    end

    if not player:hasItem(options.tool, xi.inv.TEMP_ITEMS) then
        player:messageSpecial(options.needsTool, options.tool)
        return
    end

    if player:getLocalVar('isGathering') == 1 then
        return
    end

    player:setLocalVar('isGathering', 1)
    player:sendEmote(npc, options.emote, xi.emoteMode.MOTION, false)

    player:timer(secondsEach * 1000, function(playerArg)
        playerArg:setLocalVar('isGathering', 0)

        if not playerArg:getInstance() then
            return
        end

        if math.randomInt(1, 100) <= breakChance then
            playerArg:delItem(options.tool, 1, xi.inv.TEMP_ITEMS)
            playerArg:messageSpecial(options.breaks, options.tool)
            return
        end

        local find = pick(options.finds)
        if find == 'NOTHING' then
            playerArg:messageSpecial(options.nothing)
        else
            self:onFound(playerArg, npc, find)
        end

        npc:setLocalVar('tries', npc:getLocalVar('tries') + 1)
        if
            find ~= 'WORM' and
            npc:getLocalVar('tries') >= math.randomInt(triesMin, triesMax)
        then
            move(npc, options.places)
        end
    end)
end
