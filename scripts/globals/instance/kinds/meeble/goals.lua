-----------------------------------
-- Meeble Burrows: what an expedition is about
--
-- A step names one of these as its goal. It has the hooks of an instance, with the step after the instance, or after the player.
-- They count with content:setCount(), or content:addCount(). The numbers for the three goals are in the counts of the step.
--
-- For all of them, a step can have:
--
-- text     The message with the three goals, a name in text.lua.
-- quiet    The third goal is lost when an enemy finds someone.
-- noKO     The third goal is lost when someone falls.
-----------------------------------
local text = require('scripts/globals/instance/kinds/meeble/text')
-----------------------------------
local goals = {}

local function countAll(instance)
    local count = 0
    for _ in pairs(instance:getChars()) do
        count = count + 1
    end

    return count
end

-- counts     How many have to fall.
-- only       The names that count. Everyone when left out.
-- spare      Killing one with this name loses the third goal, and does not count.
-- message    What is said for each, instead of how many there are.
goals.VANQUISH =
{
    onMobDefeated = function(content, instance, step, mob)
        local name = mob:getName()
        if name == step.spare then
            content:loseLastGoal(instance)
            return
        elseif step.only and name ~= step.only then
            return
        end

        content:addCount(instance)

        for _, player in pairs(instance:getChars()) do
            if step.message then
                player:messageSpecial(text[step.message])
            else
                player:messageSpecial(text.ENEMIES_DEFEATED, instance:getData().count, step.counts[3])
            end
        end
    end,
}

-- kinds      For each goal, the names of those that have to be down.
goals.VANQUISH_KINDS =
{
    onMobDefeated = function(content, instance, step)
        for goal, names in ipairs(step.kinds) do
            if not content:isAnyAlive(instance, names) then
                content:reachGoal(instance, goal)
            end
        end
    end,
}

-- counts     How many of the ??? have to be examined.
-- targets    How many there are, at random. The others are hidden.
goals.EXAMINE =
{
    onStep = function(content, instance, step)
        local spots = {}
        for _, npc in pairs(instance:getNpcs()) do
            if string.find(npc:getName(), '^qm%d+$') then
                table.insert(spots, npc)
            end
        end

        for index, npc in ipairs(utils.shuffle(spots)) do
            npc:setStatus(index <= step.targets and xi.status.NORMAL or xi.status.DISAPPEAR)
        end
    end,

    onTrigger = function(content, instance, step, player, npc)
        if not string.find(npc:getName(), '^qm%d+$') then
            return
        end

        if npc:getLocalVar('isExamined') == 1 then
            player:messageSpecial(text.ALREADY_DISCOVERED)
            return
        end

        npc:setLocalVar('isExamined', 1)
        player:messageSpecial(text.TARGET_DISCOVERED)
        content:addCount(instance)
    end,
}

-- minutes    For each goal, how long they have. All the time there is when left out.
goals.ARRIVE =
{
    onTrigger = function(content, instance, step, player, npc)
        if npc:getName() ~= 'Goal' then
            return
        end

        if player:getLocalVar('hasArrived') == 1 then
            player:messageSpecial(text.ALREADY_AT_GOAL)
            return
        end

        player:setLocalVar('hasArrived', 1)
        player:messageSpecial(text.GOAL_REACHED)

        local data    = instance:getData()
        local elapsed = instance:getTimeLimit() - instance:getTimeLeft()
        data.arrived = (data.arrived or 0) + 1

        for goal = 1, 3 do
            local isInTime = not step.minutes or elapsed <= step.minutes[goal] * 60
            if
                isInTime and
                (goal == 1 or data.arrived >= countAll(instance))
            then
                content:reachGoal(instance, goal)
            end
        end
    end,
}

-- npc        Who is hungry.
-- item       What they eat.
-- counts     How many.
goals.FEED =
{
    onTrigger = function(content, instance, step, player, npc)
        if npc:getName() ~= step.npc then
            return
        end

        local count = instance:getData().count
        if player:hasItem(step.item, xi.inv.TEMP_ITEMS) then
            player:delItem(step.item, 1, xi.inv.TEMP_ITEMS)
            player:messageSpecial(text.OLLEK_EATS, step.item)
            content:addCount(instance)
        elseif count >= step.counts[3] then
            player:messageSpecial(text.OLLEK_BEAMS)
        elseif count >= step.counts[2] then
            player:messageSpecial(text.OLLEK_SATISFIED)
        elseif count >= step.counts[1] then
            player:messageSpecial(text.OLLEK_CONTENT)
        else
            player:messageSpecial(text.OLLEK_FAMISHED)
        end
    end,
}

-- counts     How many have to fall, never two of a kind in a row.
goals.ALTERNATE =
{
    onMobDefeated = function(content, instance, step, mob)
        local data = instance:getData()
        if data.lastKind ~= mob:getName() then
            data.lastKind = mob:getName()
            content:addCount(instance)
        end
    end,
}

-- counts     How many have to fall, two of a different kind at about the same time.
-- within     Seconds between them.
goals.PAIRS =
{
    onMobDefeated = function(content, instance, step, mob)
        local data    = instance:getData()
        local elapsed = instance:getTimeLimit() - instance:getTimeLeft()
        local single  = data.single

        if
            single and
            single.name ~= mob:getName() and
            elapsed - single.at <= step.within
        then
            data.single = nil
            content:addCount(instance, 2)
        else
            data.single = { name = mob:getName(), at = elapsed }
        end
    end,
}

-- counts     Minutes.
goals.SURVIVE =
{
    onTick = function(content, instance, step, elapsed)
        content:setCount(instance, math.floor(elapsed / 60))
    end,
}

-- For Point_1 to Point_3. Nobody can go on to the next before everyone was at the last.
goals.POINTS =
{
    onTrigger = function(content, instance, step, player, npc)
        local point = tonumber(string.match(npc:getName(), '^Point_(%d)$'))
        if not point then
            return
        end

        local data = instance:getData()
        data.visits = data.visits or { 0, 0, 0 }

        for before = 1, point - 1 do
            if data.visits[before] < countAll(instance) then
                player:messageSpecial(text.OTHER_POINT_FIRST, before)
                return
            end
        end

        local visited = string.format('point%d', point)
        if player:getLocalVar(visited) == 1 then
            player:messageSpecial(text.BEEN_AT_POINT)
            return
        end

        player:setLocalVar(visited, 1)
        player:messageSpecial(text.ARRIVED_AT_POINT, point)
        data.visits[point] = data.visits[point] + 1

        if point == 1 or data.visits[point] >= countAll(instance) then
            content:reachGoal(instance, point)
        end
    end,
}

-- keyItem    What everyone gets for it.
goals.BOSS =
{
    onMobDefeated = function(content, instance, step)
        local keyItemText = zones[instance:getZone():getID()].text.KEYITEM_OBTAINED

        content:reachGoal(instance, 3)
        for _, player in pairs(instance:getChars()) do
            if not player:hasKeyItem(step.keyItem) then
                player:addKeyItem(step.keyItem)
                player:messageSpecial(keyItemText, step.keyItem)
            end
        end
    end,
}

return goals
