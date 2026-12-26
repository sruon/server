-----------------------------------
-- Ambuscade
-- !instance 287 ambuscade
-----------------------------------
local content = InstanceAmbuscade:new()

function content:canJoin(player)
    return player:hasKeyItem(xi.keyItem.AMBUSCADE_PRIMER_VOLUME_ONE)
end

function content:onFirstEnter(player, instance)
    player:countdown(instance:getTimeLimit())
end

function content:onTick(instance, elapsed)
    local mobs = instance:getMobs()

    for _, mob in pairs(mobs) do
        if mob:isAlive() then
            return
        end
    end

    if next(mobs) then
        instance:complete()
    end
end

return content
