-----------------------------------
-- Mission: A Nation on the Brink
-- https://ffxiclopedia.fandom.com/wiki/A_Nation_on_the_Brink
--
-- One-eyed Gwajboj comes once all beastmen fell. It is no loss when the others fall.
-- TODO: Each of the three goes for their own enemies, and has gifts
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
local content = InstanceCrystalWar:new()

content.mission    = xi.mission.id.wotg.A_NATION_ON_THE_BRINK
content.before     = 1
content.after      = 2
content.alliesWait = 120

content.steps =
{
    { name = 'beastmen', groups = { 'orcs', 'quadav', 'yagudo' } },
    { name = 'gwajboj' },
}

function content:onStep(instance, step)
    if step.name ~= 'gwajboj' then
        return
    end

    local gwajboj = GetMobByID(self:getStepMobs(instance)[1], instance)
    if gwajboj then
        gwajboj:showText(gwajboj, ID.text.NOW_YOU_FIGHT_ME)
    end
end

return content
