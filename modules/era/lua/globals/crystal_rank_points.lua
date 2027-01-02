-----------------------------------
-- Era Crystal Rank Points Module - Restores the rank points per crystal from before the May 14, 2015 version update.
-- https://forum.square-enix.com/ffxi/threads/46976
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_crystal_rank_points', xi.pre(xi.expansion.ROV))

local doubleCrystals =
{
    [xi.item.LIGHT_CRYSTAL   ] = true,
    [xi.item.DARK_CRYSTAL    ] = true,
    [xi.item.AURORA_CRYSTAL  ] = true,
    [xi.item.TWILIGHT_CRYSTAL] = true,
}

m:addOverride('xi.conquest.crystalRankPoints', function(rank, crystalId)
    local crystalWorth = doubleCrystals[crystalId] and 16 or 12

    return math.floor(4000 / (rank * 12 - crystalWorth))
end)
