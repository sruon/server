-----------------------------------
-- Quest: Sins of the Mothers
-- https://ffxiclopedia.fandom.com/wiki/Sins_of_the_Mothers
--
-- Bring Nhev and Syu Befrathi to the way out. Each follows once asked, and waits when asked again. Neither goes on while a goblin
-- is near. Yagudo put the mother to flight, and crabs the daughter. More than ten of those, and it is lost.
-- TODO: The quest
-- TODO: Where they run to. Until then, it is where they last stood away from trouble
-----------------------------------
local ID = zones[xi.zone.GHOYUS_REVERIE]
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest = xi.quest.id.crystalWar.SINS_OF_THE_MOTHERS

content.steps =
{
    { name = 'escort', groups = {}, exits = {} },
}

local people =
{
    ['Nhev_Befrathi'] = { fears = 'Yagudo_Kamari', speed = 40, lines = ID.text.NHEV },
    ['Syu_Befrathi' ] = { fears = 'Aphotic_Crab', speed = 30, lines = ID.text.SYU },
}

local stopsFor    = 'Goblin_Scrounger'
local seesFrom    = 15 -- Capture needed
local staysWithin = 4
local mostFlights = 10

local function isNear(instance, npc, name)
    for _, mob in pairs(instance:getMobs()) do
        if
            mob:getName() == name and
            mob:isAlive() and
            mob:checkDistance(npc) < seesFrom
        then
            return true
        end
    end

    return false
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.flights = 0
    data.states  = {}

    for name, person in pairs(people) do
        data.states[name] = {}

        local npc = GetNPCByID(ID.npc[string.upper(name)], instance)
        npc:initNpcAi()
        npc:setBaseSpeed(person.speed)
    end
end

function content:onTrigger(player, npc)
    local person = people[npc:getName()]
    local state  = person and npc:getInstance():getData().states[npc:getName()]
    if not state or state.isThere then
        return
    end

    if state.follows then
        state.follows = nil
        npc:clearPath()
        npc:showText(npc, person.lines.WAITS)
    else
        state.follows = player:getID()
        npc:showText(npc, person.lines.FOLLOWS)
    end
end

function content:onTick(instance, elapsed)
    local data     = instance:getData()
    local areThere = true

    for name, person in pairs(people) do
        local npc    = GetNPCByID(ID.npc[string.upper(name)], instance)
        local state  = data.states[name]
        local player = state.follows and GetPlayerByID(state.follows)

        if state.isThere then
            state.follows = nil
        elseif npc:checkDistance(instance:getWarp('way_out')) < 8 then
            state.isThere = true
            npc:clearPath()
            npc:showText(npc, person.lines.IS_THERE)
        elseif isNear(instance, npc, person.fears) then
            if state.safeAt and not state.isFleeing then
                data.flights    = data.flights + 1
                state.isFleeing = true
                state.follows   = nil
                npc:showText(npc, person.lines.FLEES)
                npc:pathTo(state.safeAt.x, state.safeAt.y, state.safeAt.z, bit.bor(xi.path.flag.RUN, xi.path.flag.SCRIPT))
            end
        elseif isNear(instance, npc, stopsFor) then
            if state.follows and not state.isAfraid then
                state.isAfraid = true
                npc:clearPath()
                npc:showText(npc, person.lines.AFRAID)
            end
        else
            state.isAfraid  = false
            state.isFleeing = false

            if elapsed % 5 == 0 then
                state.safeAt = npc:getPos()
            end

            if
                player and
                player:getInstance() and
                npc:checkDistance(player) > staysWithin
            then
                npc:pathTo(player:getXPos(), player:getYPos(), player:getZPos(), xi.path.flag.SCRIPT)
            end
        end

        areThere = areThere and state.isThere == true
    end

    if areThere then
        instance:complete()
    elseif data.flights > mostFlights then
        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(ID.text.FORCED_INTO_FLIGHT, mostFlights)
        end

        instance:fail()
    end
end

return content
