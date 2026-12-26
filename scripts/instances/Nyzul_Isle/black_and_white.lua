-----------------------------------
-- Master Trial: Black and White
-- !additem 3345
-----------------------------------
local content = InstanceMasterTrial:new()

content.steps =
{
    { name = 'fight' },
}

function content:readTrade(player, trade)
    if npcUtil.tradeHasExactly(trade, xi.item.TREATISE_ON_MONOCHROMACY) then
        return {}
    end
end

return content
