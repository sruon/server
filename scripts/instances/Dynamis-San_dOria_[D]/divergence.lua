-----------------------------------
-- Dynamis - San d'Oria [D]
-- !addkeyitem empty_hourglass
-----------------------------------
local content = InstanceDivergence:new()

content.isExtended = true

content.steps =
{
    { name = 'wave_1', boss = 'Overseers_Tombstone' },
    { name = 'wave_2', boss = 'Halphas' },
    { name = 'wave_3', boss = 'Disjoined_Elvaan' },
}

return content
