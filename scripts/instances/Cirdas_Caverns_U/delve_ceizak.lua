-----------------------------------
-- Delve: Ceizak Battlegrounds
-- !addkeyitem celadon_yantric_planchette
-----------------------------------
local content = InstanceDelve:new()

content.steps =
{
    { name = 'notorious', groups = { 'leafkin', 'umbril' } },
    { name = 'boss' },
}

return content
