-----------------------------------
-- Assault: Extermination
-- !instance 55 extermination
-- Objective: Exterminate all monsters
--
-- WIKI (JP, BG):
-- - One of the 20 carrion comes back as undead shortly after it dies. Which one is random.
-- - The undead has to die as well.
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

local undeadByCarrion =
{
    ['Carrion_Crab']  = ID.mob.UNDEAD_CRAB,
    ['Carrion_Leech'] = ID.mob.UNDEAD_LEECH,
    ['Carrion_Slime'] = ID.mob.UNDEAD_SLIME,
    ['Carrion_Toad']  = ID.mob.UNDEAD_TOAD,
}

function content:onCreated(instance, leader)
    local carrion = GetMobByID(ID.mob.CARRION_OFFSET + math.randomInt(0, 19), instance)
    if not carrion then
        return
    end

    carrion:addListener('DESPAWN', 'EXTERMINATION_UNDEAD', function(mob)
        SpawnMob(undeadByCarrion[mob:getName()], instance)
        instance:setLocalVar('undeadRaised', 1)
    end)
end

-- The last carrion can die before the undead is up.
function content:onProgress(instance, progress)
    if
        instance:getLocalVar('undeadRaised') == 1 and
        not self:isAnyAlive(instance, { 'Carrion_Crab', 'Carrion_Leech', 'Carrion_Slime', 'Carrion_Toad', 'Undead_Crab', 'Undead_Leech', 'Undead_Slime', 'Undead_Toad' })
    then
        instance:complete()
    end
end

return content
