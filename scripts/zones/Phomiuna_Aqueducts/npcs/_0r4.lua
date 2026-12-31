-----------------------------------
-- Area: Phomiuna_Aqueducts
--  NPC: _0r4 (Ornate Gate)
-- !pos -89.500 -25.500 60.000 27
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    if npc:getAnimation() == xi.animation.CLOSE_DOOR then
        npc:openDoor()
    end
end

return entity
