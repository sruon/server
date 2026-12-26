-----------------------------------
-- Instance class: Delve
--
-- Three areas. The notorious monsters of the first two keep the next door shut, the boss is behind the last.
-- https://wiki.ffo.jp/html/28708.html. It says that 6 minutes are left after the boss, in four captures it is about 150 seconds.
--
-- Fields of a step:
--
-- keyItem      From each of its monsters.
-- plasm        For each of its monsters, times how many of them have fallen in the run.
-- trashPlasm   For any other mob that falls during it.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- TODO: The beads are on the planchette. Until then: !setplayervar <player> DelveBeads <one bit for each notorious monster>
local beadsVar = 'DelveBeads'

local pulseEvery    = 180
local timeAfterBoss = 150

---@class TInstanceDelve : TInstance
InstanceDelve = InstanceDelve or Instance:extend()

local function messageAll(instance, message)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(message)
    end
end

local function addPlasm(instance, amount)
    local text = zones[instance:getZone():getID()].text
    for _, player in pairs(instance:getChars()) do
        player:addCurrency('mweya_plasm', amount)
        player:messageSpecial(text.PLASM_RECEIVED, amount)
    end
end

function InstanceDelve:prepare(player, entry)
    entry.settings.beads = player:getCharVar(beadsVar)

    return true
end

-- The first two steps have a group for each notorious monster, in the order of the yggrete shards. A bead takes one out.
function InstanceDelve:pickSteps(instance, steps)
    local beads  = instance:getSettings().beads
    local number = 0

    for index = 1, 2 do
        local groups = {}
        for _, group in ipairs(steps[index].groups) do
            if bit.band(beads, bit.lshift(1, number)) == 0 then
                table.insert(groups, group)
            end

            number = number + 1
        end

        steps[index].groups = groups
    end

    return steps
end

function InstanceDelve:onCreated(instance, leader)
    leader:setCharVar(beadsVar, 0)
end

function InstanceDelve:onStep(instance, step)
    if instance:getStage() > 1 then
        messageAll(instance, zones[instance:getZone():getID()].text.SUDDEN_CLAMOR)
    end
end

-- It stops once the last area is open.
-- TODO: Capture what the energy does to the monsters. The JP wiki has evasion for Ceizak, ice spikes for Foret, attack for Morimar.
function InstanceDelve:onTick(instance, elapsed)
    if
        elapsed > 0 and
        elapsed % pulseEvery == 0 and
        not self:getStep(instance).isBoss
    then
        messageAll(instance, zones[instance:getZone():getID()].text.DREADFUL_ENERGY)
    end
end

function InstanceDelve:onMobDefeated(instance, mob)
    if not utils.contains(mob:getID(), self:getStepMobs(instance)) then
        addPlasm(instance, self:getStep(instance).trashPlasm)
    end
end

function InstanceDelve:onGroupDefeated(instance, group)
    local data = instance:getData()
    data.fallen = (data.fallen or 0) + 1

    for _, step in ipairs(self.steps) do
        if utils.contains(group, step.groups) then
            addPlasm(instance, step.plasm * (step.isBoss and 1 or data.fallen))

            for _, player in pairs(instance:getChars()) do
                npcUtil.giveKeyItem(player, step.keyItem)
            end
        end
    end
end

function InstanceDelve:onComplete(instance)
    messageAll(instance, zones[instance:getZone():getID()].text.OPPRESSIVE_ENERGY_PASSES)
    instance:setTimeLeft(timeAfterBoss)
end
