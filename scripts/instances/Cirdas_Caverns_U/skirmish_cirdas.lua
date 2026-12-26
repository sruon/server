-----------------------------------
-- Skirmish: Cirdas Caverns
-- !addkeyitem cirdas_simulacrum
-- !setplayervar <player> SkirmishRank 3
-----------------------------------
local content = InstanceSkirmish:new()

content.map        = 2
content.rank       = 3
content.goals      = { 70 }
content.objectives = { 'VANQUISH_ENEMIES', 'VANQUISH_ALL_ENEMIES' }
content.counts     = InstanceSkirmish.count.ENEMIES
content.rewards    =
{
    xi.item.EUDAEMON_CAPE,
    xi.item.GHASTLY_STONE_P1,
    xi.item.GHASTLY_STONE,
    xi.item.NINZAS,
    xi.item.IIZAMAL,
}

function content:onMobDefeated(instance, mob)
    self:addProgress(instance, 1)
end

return content
