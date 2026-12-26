-----------------------------------
-- Quest: Honor Under Fire
-- https://ffxiclopedia.fandom.com/wiki/Honor_Under_Fire
--
-- The Arch Ahriman turns into Volker, Five Moons or Nicolaus, and back once they are beaten.
-- TODO: It does so with Blindga. Until then, it goes by how hurt it is
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest  = xi.quest.id.crystalWar.HONOR_UNDER_FIRE
content.var    = 'Prog'
content.before = 4
content.after  = 5

content.steps =
{
    { name = 'ahriman' },
}

local turnsAtHPP = { 80, 55, 30 } -- Capture needed

local function setIsHere(ahriman, isHere)
    ahriman:setStatus(isHere and xi.status.UPDATE or xi.status.INVISIBLE)
    ahriman:setUntargetable(not isHere)
    ahriman:setUnkillable(not isHere)
    ahriman:setAutoAttackEnabled(isHere)
    ahriman:setMagicCastingEnabled(isHere)
    ahriman:setMobAbilityEnabled(isHere)
end

function content:onCreated(instance, leader)
    instance:getData().turns = 0
end

function content:onTick(instance, elapsed)
    local data    = instance:getData()
    local ahriman = GetMobByID(self:getStepMobs(instance)[1], instance)
    if
        not ahriman or
        not ahriman:isAlive() or
        data.double or
        ahriman:getHPP() > (turnsAtHPP[data.turns + 1] or 0)
    then
        return
    end

    data.turns  = data.turns + 1
    data.double = instance:spawnGroup('doubles', 1)[1]

    local double = GetMobByID(data.double, instance)
    if double then
        double:setPos(ahriman:getPos())
        double:updateEnmity(ahriman:getTarget())
        setIsHere(ahriman, false)
    end
end

function content:onMobDefeated(instance, mob)
    local data = instance:getData()
    if mob:getID() ~= data.double then
        return
    end

    data.double = nil

    local ahriman = GetMobByID(self:getStepMobs(instance)[1], instance)
    if ahriman then
        ahriman:setPos(mob:getPos())
        setIsHere(ahriman, true)
    end
end

return content
