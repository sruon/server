-----------------------------------
-- Assault: Shooting Down the Baron
-- !instance 56 shooting_down_the_baron
-- Objective: Eliminate the Black Baron
-- https://ffxiclopedia.fandom.com/wiki/Shooting_Down_the_Baron
--
-- He is somewhere in the caves, and warps to another place after a while of fighting.
-- TODO: More of his places. Only one was in the capture, so he also uses those of the pugils.
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'baron' },
}

local fightsFor = 60 -- Capture needed

local function moveAway(instance, baron)
    local places = instance:getPlaces('baron')
    for _, pugil in ipairs(content:findAll(instance, 'Periqia_Pugil')) do
        table.insert(places, pugil:getSpawnPos())
    end

    local place = utils.randomEntry(places)
    baron:setPos(place.x, place.y, place.z)
end

function content:onStep(instance, step)
    moveAway(instance, self:findAll(instance, 'Black_Baron')[1])
end

function content:onTick(instance, elapsed)
    local baron = self:findAll(instance, 'Black_Baron')[1]
    if not baron:isAlive() or not baron:isEngaged() then
        return
    end

    local fought = baron:getLocalVar('fought') + 1
    baron:setLocalVar('fought', fought % fightsFor)
    if fought < fightsFor then
        return
    end

    for _, player in pairs(instance:getChars()) do
        baron:resetEnmity(player)
    end

    baron:disengage()
    moveAway(instance, baron)
end

return content
