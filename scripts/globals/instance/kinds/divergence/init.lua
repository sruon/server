-----------------------------------
-- Instance class: Dynamis - Divergence
--
-- A wave is statues and a boss. A statue that sees someone brings up its squad, and one that falls first does not.
-- The boss ends the wave: whatever is left of it goes, and the next one comes up. https://wiki.ffo.jp/html/36771.html
--
-- boss         Of a step, by name.
-- isExtended   Whether statues and bosses give more time.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

local minutesPerWave = 30

---@class TInstanceDivergence : TInstance
---@field isExtended boolean
InstanceDivergence = InstanceDivergence or Instance:extend()

local function isStatue(mob)
    return mob:getName() == 'Corporal_Tombstone'
end

local function extend(instance, minutes)
    local data = instance:getData()
    minutes = math.min(minutes, minutesPerWave - data.extended)
    if minutes == 0 then
        return
    end

    data.extended = data.extended + minutes
    instance:setTimeLeft(instance:getTimeLeft() + minutes * 60)

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(zones[player:getZoneID()].text.STAY_EXTENDED, minutes)
        player:countdown(instance:getTimeLeft())
    end
end

-- The ids after a statue, up to the next one, are its squad.
function InstanceDivergence:onCreated(instance, leader)
    local bosses = {}
    for _, step in ipairs(self.steps) do
        table.insert(bosses, step.boss)
    end

    local mobs = {}
    for _, mob in pairs(instance:getMobs()) do
        table.insert(mobs, mob)
    end

    table.sort(mobs, function(a, b)
        return a:getID() < b:getID()
    end)

    local squads = {}
    local squad
    for _, mob in ipairs(mobs) do
        if isStatue(mob) then
            squad = {}
            squads[mob:getID()] = squad
        elseif utils.contains(mob:getName(), bosses) then
            squad = nil
        elseif squad then
            table.insert(squad, mob:getID())
        end
    end

    instance:getData().squads = squads
end

function InstanceDivergence:onStep(instance, step)
    instance:getData().extended = 0

    for _, mobId in ipairs(self:getStepMobs(instance)) do
        if GetMobByID(mobId, instance):getName() == step.boss then
            self:setGoal(instance, self:areDown({ mobId }))
        end
    end
end

function InstanceDivergence:onStepDone(instance, step)
    for _, mob in pairs(instance:getMobs()) do
        if mob:isSpawned() then
            DespawnMob(mob:getID(), instance)
        end
    end
end

-- TODO: The color of its eyes, and what its squad resists with it
function InstanceDivergence:onMobSpawn(instance, mob)
    if not isStatue(mob) then
        return
    end

    mob:addListener('ENGAGE', 'DIVERGENCE_SQUAD', function(statue, target)
        for _, mobId in ipairs(instance:getData().squads[statue:getID()]) do
            local member = SpawnMob(mobId, instance)
            if member then
                member:updateEnmity(target)
            end
        end

        statue:removeListener('DIVERGENCE_SQUAD')
    end)
end

function InstanceDivergence:onMobDefeated(instance, mob)
    if not self.isExtended then
        return
    end

    if isStatue(mob) then
        extend(instance, 1)
    elseif mob:getName() == self:getStep(instance).boss then
        extend(instance, minutesPerWave)
    end
end
