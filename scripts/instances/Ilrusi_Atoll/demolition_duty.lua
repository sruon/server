-----------------------------------
-- Assault: Demolition Duty
-- !instance 55 demolition_duty
-- Objective: Demolish the shipwrecks
-- https://ffxiclopedia.fandom.com/wiki/Demolition_Duty
--
-- Uzhahn lends an automaton to whoever asks. It walks after them, and goes to work on each of the five wrecks it comes near.
-- A crab comes out of each wreck. Left alone, the automaton blows itself up. Uzhahn has another one, but it costs points.
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

-- What is behind each wreck, in the order of their ids.
local passages = { '_jj4', '_jj6', '_jj7', '_jj8', '_jj9' }

local worksFrom  = 12
local leftBehind = 25 -- Capture needed
local countdown  = 5
local crabAfter  = 65

local function getAutomaton(instance)
    local automaton = content:findAll(instance, 'Demolition_Automaton')[1]
    return automaton:isAlive() and automaton
end

local function countLeft(instance)
    local left = 0
    for _, wreck in ipairs(content:findAll(instance, 'Wreckage')) do
        if wreck:isAlive() then
            left = left + 1
        end
    end

    return left
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.handedOut = 0
    data.worked    = {}
end

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Wreckage' then
        mob:setAutoAttackEnabled(false)
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setMobMod(xi.mobMod.NO_AGGRO, 1)
    elseif mob:getName() == 'Demolition_Automaton' then
        mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    end
end

-- The wrecks are there from the start.
function content:onFirstEnter(player, instance)
    if not instance:getData().hasWrecks then
        instance:getData().hasWrecks = true
        instance:spawnGroup('wreckage')
    end
end

local function handOut(instance, player, npc)
    local data      = instance:getData()
    local automaton = GetMobByID(instance:spawnGroup('automaton')[1] or 0, instance)
    if not automaton then
        return
    end

    data.master    = player:getID()
    data.handedOut = data.handedOut + 1
    data.blowsIn   = nil
    npc:showText(npc, ID.text.UZHAHN_OFFSET + (data.handedOut == 1 and 0 or 4))
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()

    if npc:getName() == 'Uzhahn' then
        local automaton = getAutomaton(instance)
        if instance:completed() then
            npc:showText(npc, ID.text.UZHAHN_OFFSET + 7)
        elseif data.handedOut > 0 and countLeft(instance) == 0 then
            npc:showText(npc, ID.text.UZHAHN_OFFSET + 6, self:getPoints(instance))
            instance:complete()
        elseif not automaton then
            handOut(instance, player, npc)
        elseif automaton:checkDistance(npc) > 10 then
            npc:showText(npc, ID.text.UZHAHN_OFFSET + 3)
        elseif automaton:getHPP() < 100 then
            automaton:setHP(automaton:getMaxHP())
            npc:showText(npc, ID.text.UZHAHN_OFFSET + 1)
        else
            npc:showText(npc, ID.text.UZHAHN_OFFSET + 2)
        end
    elseif npc:getName() == 'Demolition_Automaton' then
        data.master = player:getID()
        if data.blowsIn then
            data.blowsIn = nil
            npc:showText(npc, ID.text.AUTOMATON_OFFSET + 10)
        end
    end
end

local function goToWork(instance, automaton)
    local data = instance:getData()
    for index, wreck in ipairs(content:findAll(instance, 'Wreckage')) do
        if wreck:isAlive() and automaton:checkDistance(wreck) < worksFrom then
            data.blowsIn = nil

            if not automaton:isEngaged() then
                automaton:engage(wreck:getTargID())
                automaton:showText(automaton, ID.text.AUTOMATON_OFFSET + 11)
            end

            local worked = (data.worked[index] or 0) + 1
            data.worked[index] = worked

            return worked
        end
    end
end

function content:onTick(instance, elapsed)
    local data      = instance:getData()
    local automaton = getAutomaton(instance)
    if not automaton then
        return
    end

    local worked = goToWork(instance, automaton)
    if worked then
        if worked == crabAfter then
            local crab = GetMobByID(instance:spawnGroup('crabs', 1)[1] or 0, instance)
            if crab then
                crab:setPos(automaton:getXPos() + 1, automaton:getYPos(), automaton:getZPos())
                crab:updateEnmity(automaton)
            end
        end

        return
    end

    local master = data.master and GetPlayerByID(data.master)
    if
        master and
        master:getInstance() and
        master:isAlive() and
        automaton:checkDistance(master) < leftBehind
    then
        self:walkAfter(automaton, master, 3)
    elseif not data.blowsIn then
        data.blowsIn = countdown
        automaton:clearPath()
        automaton:showText(automaton, ID.text.AUTOMATON_OFFSET)
        automaton:showText(automaton, ID.text.AUTOMATON_OFFSET + 3)
    else
        automaton:showText(automaton, ID.text.AUTOMATON_OFFSET + 9 - data.blowsIn)
        data.blowsIn = data.blowsIn - 1
        if data.blowsIn == 0 then
            data.blowsIn = nil
            automaton:showText(automaton, ID.text.AUTOMATON_OFFSET + 9)
            DespawnMob(automaton:getID(), instance)
        end
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getName() ~= 'Wreckage' then
        return
    end

    for index, wreck in ipairs(self:findAll(instance, 'Wreckage')) do
        if wreck:getID() == mob:getID() then
            self:openDoor(instance, passages[index])
        end
    end
end

-- 3,000 with the first one in the capture. Capture needed for what each other one costs.
function content:getPoints(instance)
    return math.floor((3000 - 200 * math.max(instance:getData().handedOut - 1, 0)) / 3)
end

return content
