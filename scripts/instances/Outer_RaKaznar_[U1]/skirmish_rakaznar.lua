-----------------------------------
-- Skirmish: Outer Ra'Kaznar
-- !addkeyitem rakaznar_simulacrum
-- !setplayervar <player> SkirmishRank 3
-----------------------------------
local content = InstanceSkirmish:new()

content.map        = 3
content.rank       = 3
content.goals      = { 50, 100 }
content.objectives = { 'COLLECT_FRAGMENTS', 'COLLECT_MORE_FRAGMENTS' }
content.counts     = InstanceSkirmish.count.FRAGMENTS
content.rewards    =
{
    xi.item.EUDAEMON_RING,
    xi.item.PHILOSOPHERS_STONE,
    xi.item.PHILOSOPHERS_STONE,
    xi.item.PULCHRIDOPT_WING,
    xi.item.PULCHRIDOPT_WING,
}

-- Any other foe has one.
local fragments =
{
    ['Shambling_Naraka'    ] = 5,
    ['Watchdog_Orthrus'    ] = 6,
    ['Impervious_Marolith' ] = 7,
    ['Cantankerous_Yztarg' ] = 8,
    ['Acrimonious_Dullahan'] = 9,
    ['Unwavering_Ironclad' ] = 12,
}

-- TODO: Coffers on the way have three or four
function content:onMobDefeated(instance, mob)
    self:addProgress(instance, fragments[mob:getName()] or 1)
end

return content
