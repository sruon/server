-----------------------------------
-- Quest: Bonds That Never Die
-- https://ffxiclopedia.fandom.com/wiki/Bonds_That_Never_Die
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest  = xi.quest.id.crystalWar.BONDS_THAT_NEVER_DIE
content.var    = 'Prog'
content.before = 3
content.after  = 4

content.steps =
{
    { name = 'behemoth' },
}

return content
