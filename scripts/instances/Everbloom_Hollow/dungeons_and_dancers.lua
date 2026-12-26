-----------------------------------
-- Mission: Dungeons and Dancers
-- https://ffxiclopedia.fandom.com/wiki/Dungeons_and_Dancers
--
-- A maze with walls to blow up. Most take an explosive. Three need firesand at the wall, and then the switch of that colour.
-- TODO: The red fuse, two of the walls, and where the second goblin is
-- TODO: Bombs that go off next to a wall can bring it down too
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
local content = InstanceCrystalWar:new()

content.mission       = xi.mission.id.wotg.DUNGEONS_AND_DANCERS
content.var           = 'Status'
content.before        = 1
content.after         = 2
content.isKeyTomorrow = true

content.steps =
{
    { name = 'maze', groups = {}, exits = {} },
}

local mostExplosives = 3
local goblinLeaves   = 3

-- Where one can be set at each wall, with the event that asks. The client ties the events to these.
local walls =
{
    ['qm9' ] = { event = 12, door = '_ke1' },
    ['qm10'] = { event = 13, door = '_ke1' },
    ['qm11'] = { event = 14, door = '_ke2' },
    ['qm12'] = { event = 15, door = '_ke2' },
    ['qm13'] = { event = 16, door = '_ke3' },
    ['qm14'] = { event = 17, door = '_ke3' },
    ['qm15'] = { event = 18, door = '_ke4' },
    ['qm16'] = { event = 19, door = '_ke4' },
    ['qm18'] = { event = 20, door = '_ke6' },
    ['qm19'] = { event = 21, door = '_ke6' },
    ['qm20'] = { event = 22, door = '_ke7' },
    ['qm21'] = { event = 23, door = '_ke7' },
    ['qm22'] = { event = 24, door = '_ke8' },
    ['qm23'] = { event = 25, door = '_kee' },
    ['qm24'] = { event = 26, door = '_kee' },
    ['qm25'] = { event = 27, door = '_kef' },
    ['qm26'] = { event = 28, door = '_kef' },
}

-- The colour is what the client calls it. Red is 0.
local fuses =
{
    ['qm17'] = { event = 33, door = '_ke5', colour = 1 },
    ['qm27'] = { event = 34, door = '_keh', colour = 2 },
}

local event =
{
    CAIT_SITH    = 31,
    FIRST_SWITCH = 35, -- of red, the others follow
    EXIT         = 38,
    EXPLOSIVES   = 100,
}

local takeOne = 101

local function findBy(list, csid)
    for _, entry in pairs(list) do
        if entry.event == csid then
            return entry
        end
    end
end

local function isStanding(instance, name)
    for _, npc in pairs(instance:getNpcs()) do
        if npc:getName() == name then
            return npc:getAnimation() == xi.animation.CLOSE_DOOR
        end
    end

    return false
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.hasFiresand = false
    data.attached    = {}
    data.left        = 0
end

function content:onFirstEnter(player, instance)
    for _ = 1, 2 do
        player:addTempItem(xi.item.RATSTAIL_EXPLOSIVE)
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getName() ~= 'Goblin_Reaver' then
        return
    end

    instance:getData().left = goblinLeaves

    local leftovers = GetNPCByID(ID.npc.LEFTOVERS, instance)
    leftovers:setPos(mob:getPos())
    leftovers:setStatus(xi.status.NORMAL)
end

function content:onTrigger(player, npc)
    local instance = player:getInstance()
    local data     = instance:getData()
    local name     = npc:getName()
    local wall     = walls[name]
    local fuse     = fuses[name]

    if wall and isStanding(instance, wall.door) then
        if player:getItemCount(xi.item.RATSTAIL_EXPLOSIVE) == 0 then
            player:messageSpecial(ID.text.HAVE_RUN_OUT, xi.item.RATSTAIL_EXPLOSIVE)
        else
            player:startEvent(wall.event)
        end
    elseif fuse and not data.hasFiresand then
        player:startEvent(event.CAIT_SITH)
    elseif fuse and not data.attached[fuse.colour] then
        player:startEvent(fuse.event)
    elseif name == 'Switch' then
        local colour = npc:getID() - ID.npc.SWITCH_OFFSET

        if data.attached[colour] == nil then
            player:messageSpecial(ID.text.SWITCH_NO_RESPONSE, colour)
        elseif data.attached[colour] == 'blown' then
            player:messageSpecial(ID.text.SWITCH_ALREADY_USED, colour)
        else
            player:startEvent(event.FIRST_SWITCH + colour)
        end
    elseif npc:getID() == ID.npc.LEFTOVERS then
        player:startEvent(event.EXPLOSIVES, data.left)
    elseif npc:getID() == ID.npc.MAZE_EXIT then
        player:startEvent(event.EXIT)
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    local data     = instance:getData()
    local wall     = findBy(walls, csid)
    local fuse     = findBy(fuses, csid)

    if csid == event.CAIT_SITH then
        data.hasFiresand = true
    elseif csid == event.EXPLOSIVES and option == takeOne and data.left > 0 then
        if player:getItemCount(xi.item.RATSTAIL_EXPLOSIVE) >= mostExplosives then
            player:messageSpecial(ID.text.CANNOT_CARRY_MORE, xi.item.RATSTAIL_EXPLOSIVE)
            return
        end

        data.left = data.left - 1
        player:addTempItem(xi.item.RATSTAIL_EXPLOSIVE)
        player:messageSpecial(ID.text.TEMPORARY_ITEM, xi.item.RATSTAIL_EXPLOSIVE)

        if data.left == 0 then
            npc:setStatus(xi.status.DISAPPEAR)
        end
    elseif option ~= 1 then
        return
    elseif wall then
        if
            isStanding(instance, wall.door) and
            player:delItem(xi.item.RATSTAIL_EXPLOSIVE, 1, xi.inv.TEMP_ITEMS)
        then
            self:openDoor(instance, wall.door)
        end
    elseif fuse and data.hasFiresand and not data.attached[fuse.colour] then
        data.attached[fuse.colour] = 'attached'
        player:messageSpecial(ID.text.ATTACHED_TO_FUSE, xi.item.JAR_OF_FIRESAND, fuse.colour)
    elseif csid == event.EXIT then
        instance:complete()
    else
        for _, other in pairs(fuses) do
            if
                csid == event.FIRST_SWITCH + other.colour and
                data.attached[other.colour] == 'attached'
            then
                data.attached[other.colour] = 'blown'
                self:openDoor(instance, other.door)
                player:messageSpecial(ID.text.THUNDEROUS_EXPLOSION)
            end
        end
    end
end

return content
