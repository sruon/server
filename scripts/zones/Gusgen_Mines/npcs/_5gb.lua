-----------------------------------
-- Area: Gusgen Mines
--  NPC: _5gb (Lever B)
-- !pos 19.999 -40.561 -54.198 196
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

            GetNPCByID(lever - 7):setAnimation(xi.animation.CLOSE_DOOR) --close door C
            GetNPCByID(lever - 6):setAnimation(xi.animation.OPEN_DOOR) --open door B
            GetNPCByID(lever - 5):setAnimation(xi.animation.CLOSE_DOOR) --close door A
        end
    end)
end

return entity
