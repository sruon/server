-----------------------------------
-- Legion
-----------------------------------
local content = Instance:new()

content.steps =
{
    { name = 'wave_1' },
    { name = 'wave_2' },
    { name = 'wave_3' },
}

-- TODO: The pass says which hall it is for. Mayuyu sells it.
function content:readTrade(player, trade)
    if npcUtil.tradeHasExactly(trade, xi.item.LEGION_PASS) then
        return { hall = 1 }, { xi.item.LEGION_PASS, 753, VanadielTime(), 0, 0, 1 }
    end
end

return content
