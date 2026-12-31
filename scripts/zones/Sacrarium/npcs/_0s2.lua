-----------------------------------
-- Area: Sacrarium
--  NPC: _0s2 (Wooden Gate)
-- !pos 60.000 -3.500 97.370 28
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    if npc:getAnimation() == xi.animation.CLOSE_DOOR then
        npc:openDoor()
    end
end

return entity
