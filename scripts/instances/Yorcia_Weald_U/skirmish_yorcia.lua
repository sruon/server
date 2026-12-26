-----------------------------------
-- Skirmish: Yorcia Weald
-----------------------------------
local content = InstanceSkirmish:new()

content.steps =
{
    { name = 'floor_1' },
    { name = 'floor_2', warp = 'floor_2' },
}

return content
