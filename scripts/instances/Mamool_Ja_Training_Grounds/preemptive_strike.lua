-----------------------------------
-- Assault: Preemptive Strike
-- !instance 66 preemptive_strike
-- Objective: Destroy the assassins
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'assassins' },
}

return content
