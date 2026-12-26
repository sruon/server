-----------------------------------
-- Sortie
-- !addkeyitem shiny_rakaznarian_plate
-----------------------------------
local content = Instance:new()

local groups = { 'sector_a', 'sector_b', 'sector_e' }

function content:onCreated(instance, leader)
    for _, group in ipairs(groups) do
        instance:spawnGroup(group)
    end
end

function content:onFirstEnter(player, instance)
    player:addKeyItem(xi.keyItem.DULL_RAKAZNARIAN_PLATE)
end

-- TODO: The devices and bitzers. Until then, clearing the first sector takes everyone to its basement.
function content:onGroupDefeated(instance, group)
    if group == 'sector_a' then
        for _, player in pairs(instance:getChars()) do
            player:setPos(instance:getWarp('sector_e'))
        end
    end
end

return content
