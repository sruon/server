-----------------------------------
-- The Voracious Beast (Garazu-Horeizu)
--
-- He calls copies of the Destiny Destroyers and of the players. Only he has to fall.
-- TODO: A Paragon's Gloam for each player, with their job and looks
-----------------------------------
local ID = zones[xi.zone.GWORA_THRONE_ROOM]
-----------------------------------
local content = InstanceVoraciousBeast:new()

content.steps =
{
    { name = 'garazu' },
}

local timeToCopies = 90

function content:onTick(instance, elapsed)
    if elapsed ~= (instance:getData().beganAt or elapsed) + timeToCopies then
        return
    end

    local garazu = GetMobByID(ID.mob.GARAZU_HOREIZU, instance)
    if garazu then
        garazu:showText(garazu, ID.text.CALL_UPON_THE_SOULS)
    end

    instance:spawnGroup('copies')
end

function content:onMobDefeated(instance, mob)
    local line = mob:getID() - ID.mob.DESTINY_DESTROYERS_OFFSET
    if line >= 0 and line < 3 then
        mob:showText(mob, ID.text.DESTROYER_FALLS + line)
    end
end

return content
