-----------------------------------
-- Quest: In a Haze of Glory
-- https://ffxiclopedia.fandom.com/wiki/In_a_Haze_of_Glory
--
-- Only the turret at the far end has to fall.
-- TODO: It throws a grenade from time to time
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest  = xi.quest.id.crystalWar.IN_A_HAZE_OF_GLORY
content.var    = 'Prog'
content.before = 1
content.after  = 2

content.steps =
{
    { name = 'turret' },
}

return content
