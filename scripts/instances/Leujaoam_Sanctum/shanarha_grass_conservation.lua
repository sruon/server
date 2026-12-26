-----------------------------------
-- Assault: Shanarha Grass Conservation
-- !instance 69 shanarha_grass_conservation
-- Objective: Protect the vegetation
-- https://ffxiclopedia.fandom.com/wiki/Shanarha_Grass_Conservation
--
-- Twenty coneys set out from the start to eat the grass. It is lost when all of it is gone, and pays for what is left.
-- TODO: They run off when they are hurt, and heal when nobody follows.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'coneys' },
}

local patches     = 10 -- Capture needed. One in each area of the capture had grass, out of 31 places.
local setsOutAt   = 40
local secondsEach = 30 -- Capture needed. For each of the four looks of a patch.
local gone        = 4

local function isGrass(npc)
    return npc:getStatus() == xi.status.NORMAL
end

function content:onCreated(instance, leader)
    for index, npc in ipairs(utils.shuffle(self:findAll(instance, 'Vegetation'))) do
        npc:setStatus(index <= patches and xi.status.NORMAL or xi.status.DISAPPEAR)
    end
end

function content:onTick(instance, elapsed)
    if elapsed < setsOutAt then
        return
    end

    local grass = {}
    for _, npc in ipairs(self:findAll(instance, 'Vegetation')) do
        if isGrass(npc) then
            table.insert(grass, npc)
        end
    end

    if #grass == 0 then
        instance:fail()
        return
    end

    for _, coney in ipairs(self:findAll(instance, 'Coney')) do
        if coney:isAlive() and not coney:isEngaged() then
            local mealId = coney:getLocalVar('meal')
            local meal   = mealId > 0 and GetNPCByID(mealId, instance)
            if not meal or not isGrass(meal) then
                meal = utils.randomEntry(grass)
                coney:setLocalVar('meal', meal:getID())
            end

            if coney:checkDistance(meal) > 3 then
                if not coney:isFollowingPath() then
                    coney:pathTo(meal:getXPos(), meal:getYPos(), meal:getZPos(), xi.path.flag.SCRIPT)
                end
            else
                meal:setLocalVar('eaten', meal:getLocalVar('eaten') + 1)
                if meal:getLocalVar('eaten') >= gone * secondsEach then
                    meal:setStatus(xi.status.DISAPPEAR)
                end
            end
        end
    end
end

function content:onTrigger(player, npc)
    if npc:getName() == 'Vegetation' then
        player:messageSpecial(ID.text.GRASS_OFFSET + math.floor(npc:getLocalVar('eaten') / secondsEach))
    end
end

-- 3,200 in the capture, with six patches left that were seen.
function content:getPoints(instance)
    local left = 0
    for _, npc in ipairs(self:findAll(instance, 'Vegetation')) do
        if isGrass(npc) then
            left = left + 1
        end
    end

    return math.floor((2000 + 200 * left) / 3)
end

return content
