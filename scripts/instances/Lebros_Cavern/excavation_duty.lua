-----------------------------------
-- Assault: Excavation Duty
-- !instance 63 excavation_duty
-- Objective: Break through the rocks
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'rocks' },
}

return content
