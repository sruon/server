-----------------------------------
-- Salvage: Silver Sea Remnants
-- TODO: No floor past the entrance is scripted.
-----------------------------------
local content = InstanceSalvage:new()

function content:onCreated(instance, leader)
    instance:setStage(1)
    instance:setProgress(1)
end

function content:onFirstEnter(player, instance)
    xi.salvage.instanceRegister(player, xi.item.CAGE_OF_S_REMNANTS_FIREFLIES)
end

function content:onEventFinish(player, csid, option, npc)
    if csid == 101 then
        xi.salvage.introduce(player)
    end
end

return content
