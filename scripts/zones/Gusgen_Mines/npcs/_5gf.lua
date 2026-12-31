-----------------------------------
-- Area: Gusgen Mines
--  NPC: _5gf (Lever C)
-- !pos 44 -40.561 -54.199 196
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    npc:openDoor(2) -- Lever animation

    npc:timer(750, function(npcArg)
        local lever = npcArg:getID()

        if GetNPCByID(lever - 6):getAnimation() == xi.animation.CLOSE_DOOR then
            -- send dustcloud animation
            SendEntityVisualPacket(GetNPCByID(lever - 6):getID(), 'kem1')

            GetNPCByID(lever - 8):setAnimation(xi.animation.CLOSE_DOOR) -- close door F
            GetNPCByID(lever - 7):setAnimation(xi.animation.CLOSE_DOOR) -- close door E
            GetNPCByID(lever - 6):setAnimation(xi.animation.OPEN_DOOR) -- open door D
        end
    end)
end

return entity
