-----------------------------------
-- Assault: Wamoura Farm Raid
-- !instance 63 wamoura_farm_raid
-- Objective: Exterminate the wamouracampas
-- TODO: Some should turn into a Ranch Wamoura after 10 to 20 minutes, and killing those should pay extra points.
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'wamouracampas' },
}

return content
