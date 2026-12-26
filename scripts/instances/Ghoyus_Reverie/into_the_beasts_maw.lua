-----------------------------------
-- Mission: Into the Beast's Maw
-- https://ffxiclopedia.fandom.com/wiki/Into_the_Beast%27s_Maw
--
-- Only Count Bifrons has to fall.
-----------------------------------
local content = InstanceCrystalWar:new()

content.mission       = xi.mission.id.wotg.INTO_THE_BEASTS_MAW
content.var           = 'Status'
content.before        = 4
content.after         = 5
content.isKeyTomorrow = true

content.steps =
{
    { name = 'bifrons' },
}

return content
