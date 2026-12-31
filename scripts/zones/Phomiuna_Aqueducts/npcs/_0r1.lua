-----------------------------------
-- Area: Phomiuna_Aqueducts
--  NPC: _0r2 (Iron Gate)
-- !pos -140.000 -25.500 49.000 27
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    if npc:getAnimation() == xi.animation.CLOSE_DOOR then
        npc:openDoor()
    end
end

return entity
