-----------------------------------
-- Dynamis - San d'Oria [D], the shared one
-----------------------------------
local content = InstanceDivergence:new()

content.isExtended = false

content.steps =
{
    { name = 'wave_1', boss = 'Overseers_Tombstone' },
    { name = 'wave_2', boss = 'Halphas' },
}

-- The other choices of the footprints only ask how the area is doing.
function content:readOption(player, option)
    if option == bit.lshift(1, 16) then
        return {}
    end
end

-- The third and fourth are when it opened and when it opens next.
function content:eventParams(player)
    local now = VanadielTime()

    return { 0, 139, now, now, 16, 0, 0, 1 }
end

return content
