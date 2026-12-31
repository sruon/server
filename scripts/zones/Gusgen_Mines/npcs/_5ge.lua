-----------------------------------
-- Area: Gusgen Mines
--  NPC: _5ge (Lever E)
-- !pos 20 -20.561 143.801 196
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

            GetNPCByID(lever - 7):setAnimation(xi.animation.CLOSE_DOOR) -- close door F
            GetNPCByID(lever - 6):setAnimation(xi.animation.OPEN_DOOR) -- open door E
            GetNPCByID(lever - 5):setAnimation(xi.animation.CLOSE_DOOR) -- close door D
        end
    end)
end

return entity
