-----------------------------------
-- Moblin Maze Mongers: Sanitization Team Gamma
-----------------------------------
local content = InstanceMaze:new()

content.steps =
{
    { name = 'floor_1' },
    { name = 'floor_2', warp = 'floor_2' },
    { name = 'floor_3', groups = { 'floor_1' }, warp = 'floor_3' },
}

return content
