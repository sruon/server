-----------------------------------
-- Mission: Prelude to a Storm
-- https://ffxiclopedia.fandom.com/wiki/Prelude_to_a_Storm
--
-- Pesoso has to be told when it begins, and when it is over. In between are three rooms, where they keep coming.
-- TODO: The last of the first two rooms runs to the way on and blows it open
-----------------------------------
local ID = zones[xi.zone.GHOYUS_REVERIE]
-----------------------------------
local content = InstanceCrystalWar:new()

content.mission = xi.mission.id.wotg.PRELUDE_TO_A_STORM
content.var     = 'Status'
content.before  = 1
content.after   = 2

-- How many fall in each room is from two captures: about 20, 40 and 50.
content.steps =
{
    { name = 'briefing', groups = {}, exits = { [1] = 'room_1' } },
    { name = 'room_1', kills = 20 },
    { name = 'room_2', kills = 40, opens = '_ll3' },
    { name = 'room_3', groups = { 'room_2', 'room_3' }, kills = 50, opens = '_ll2' },
    { name = 'report', groups = {}, exits = {} },
}

local event =
{
    BRIEFING = 7,
    NOT_YET  = 8,
    REPORT   = 9,
}

function content:onStep(instance, step)
    local data = instance:getData()
    data.kills = 0

    if step.kills then
        self:setGoal(instance, function()
            return data.kills >= step.kills
        end)
    elseif step.name == 'report' then
        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(ID.text.ALL_HOSTILES_CLEARED)
        end
    end
end

function content:onMobDefeated(instance, mob)
    local data = instance:getData()
    data.kills = data.kills + 1
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Pesoso' then
        return
    end

    local step = self:getStep(player:getInstance())
    if step.name == 'briefing' then
        player:startEvent(event.BRIEFING)
    elseif step.name == 'report' then
        player:startEvent(event.REPORT)
    else
        player:startEvent(event.NOT_YET)
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    if csid == event.BRIEFING and self:getStep(instance).name == 'briefing' then
        self:takeExit(instance, 1)
    elseif csid == event.REPORT and self:getStep(instance).name == 'report' then
        instance:complete()
    end
end

-- The sooner, the better the reward.
-- TODO: Capture where the limits are. This is what the mission's script guessed
function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        if player:getCurrentMission(xi.mission.log_id.WOTG) == self.mission then
            xi.mission.setVar(player, xi.mission.log_id.WOTG, self.mission, 'Option', math.floor(instance:getTimeLeft() / utils.minutes(10)) + 1)
        end
    end
end

return content
