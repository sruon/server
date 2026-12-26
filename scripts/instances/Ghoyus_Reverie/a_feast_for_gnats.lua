-----------------------------------
-- Quest: A Feast for Gnats
-- https://ffxiclopedia.fandom.com/wiki/A_Feast_for_Gnats
--
-- Only the belfry has to fall, and Romaa Mihgo must not. It calls quadav when it is hit, and gigas come later.
-- TODO: The quest
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest      = xi.quest.id.crystalWar.A_FEAST_FOR_GNATS
content.mustLive   = { 'Romaa_Mihgo' }
content.alliesWait = 120 -- Capture needed

content.steps =
{
    { name = 'belfry' },
}

local gigasAtHPP = 90 -- Capture needed

function content:onTick(instance, elapsed)
    local data   = instance:getData()
    local belfry = GetMobByID(self:getStepMobs(instance)[1], instance)
    if not belfry then
        return
    end

    if not data.hasDefenders and belfry:getHPP() < 100 then
        data.hasDefenders = true
        instance:spawnGroup('defenders')
    end

    if not data.hasGigas and belfry:getHPP() < gigasAtHPP then
        data.hasGigas = true
        instance:spawnGroup('gigas')
    end
end

return content
