-----------------------------------
-- Assault: Stop the Bloodshed
-- !instance 56 stop_the_bloodshed
-- Objective: Exterminate the chigoes
-- https://ffxiclopedia.fandom.com/wiki/Stop_the_Bloodshed
--
-- The 35 chigoes have to fall. The three breeders do not.
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'chigoes' },
}

return content
