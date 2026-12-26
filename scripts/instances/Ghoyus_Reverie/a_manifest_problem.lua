-----------------------------------
-- Quest: A Manifest Problem
-- https://ffxiclopedia.fandom.com/wiki/A_Manifest_Problem
--
-- Yagudo keep coming until Laa Yaku the Austere fell. Then all that are left have to.
-- TODO: The quest
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest = xi.quest.id.crystalWar.A_MANIFEST_PROBLEM

content.steps =
{
    { name = 'yagudo',  timeLimit = 300 },
    { name = 'austere', keep = true },
}

function content:onMobDefeated(instance, mob)
    if mob:getName() ~= 'Laa_Yaku_the_Austere' then
        return
    end

    for _, mobId in ipairs(self:getStepMobs(instance)) do
        local other = GetMobByID(mobId, instance)
        if other then
            other:setRespawnTime(0)
        end
    end
end

return content
