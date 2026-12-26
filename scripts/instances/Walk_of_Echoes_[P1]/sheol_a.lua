-----------------------------------
-- Odyssey: Sheol A
-- !addkeyitem moglophone
--
-- Bare: players can enter, go between the floors and leave. Nothing to win yet.
-----------------------------------
local content = InstanceOdyssey:new()

local confluxEvent      = 1000
local translocatorEvent = 1020
local unlockVar         = 'OdysseySheolA'

-- Odd confluxes go up a floor, even ones go down.
local function onConfluxTrigger(player, number)
    local lower = math.floor((number + 1) / 2)
    local from  = number % 2 == 1 and lower or lower + 1
    local to    = number % 2 == 1 and lower + 1 or lower

    player:startEvent(confluxEvent + number - 1, from, to)
end

-- Which translocators the menu hides: the one they are at, and those they never used. The first is always known.
local function getHidden(player, number)
    local unlocked = bit.bor(player:getCharVar(unlockVar), 1)

    return bit.bor(bit.band(bit.bnot(unlocked), 7), bit.lshift(1, number - 1))
end

local function onTranslocatorTrigger(player, number)
    player:setCharVar(unlockVar, bit.bor(player:getCharVar(unlockVar), bit.lshift(1, number - 1)))
    player:startEvent(translocatorEvent + number - 1, number * 2 - 1, getHidden(player, number))
end

function content:onCreated(instance, leader)
    for _, npc in pairs(instance:getNpcs()) do
        local name, number = npc:getName():match('^(%a+_?%a*)_#(%d+)$')
        local onTrigger    = name == 'Translocator' and onTranslocatorTrigger or onConfluxTrigger

        npc:addListener('ON_TRIGGER', 'SHEOL_TRIGGER', function(player)
            onTrigger(player, tonumber(number))
        end)
    end

    instance:spawnGroup('nostos')
end

function content:onEventUpdate(player, csid, option, npc)
    local conflux      = csid - confluxEvent + 1
    local translocator = csid - translocatorEvent + 1
    local warp

    if conflux >= 1 and conflux <= 12 then
        warp = string.format('conflux_%d', conflux)
    elseif
        translocator >= 1 and translocator <= 3 and
        option >= 1 and option <= 3 and
        bit.band(getHidden(player, translocator), bit.lshift(1, option - 1)) == 0
    then
        warp = string.format('translocator_%d', option)
    else
        return 0
    end

    return self:warpTo(player, warp)
end

return content
