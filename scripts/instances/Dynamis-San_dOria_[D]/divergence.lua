-----------------------------------
-- Dynamis - San d'Oria [D]
-- !addkeyitem empty_hourglass
-----------------------------------
local content = Instance:new()

content.steps =
{
    { name = 'wave_1' },
    { name = 'wave_2', addedTime = utils.minutes(30) },
    { name = 'wave_3', addedTime = utils.minutes(30) },
}

return content
