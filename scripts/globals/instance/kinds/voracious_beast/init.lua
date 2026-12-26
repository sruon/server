-----------------------------------
-- Instance class: The Voracious Beast, both battles of The Voracious Resurgence 11-2
--
-- Others fight at the side of the players. They wait for a player to draw first. It is no loss when they fall.
-- https://wiki.ffo.jp/html/39108.html
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

---@class TInstanceVoraciousBeast : TInstance
InstanceVoraciousBeast = InstanceVoraciousBeast or Instance:extend()

-- instance:getData().beganAt is when someone drew. The scripts count from there.
function InstanceVoraciousBeast:onTick(instance, elapsed)
    local data = instance:getData()
    if not data.beganAt then
        for _, player in pairs(instance:getChars()) do
            if player:isEngaged() then
                data.beganAt = elapsed
            end
        end

        return
    end

    for _, mob in pairs(instance:getMobs()) do
        if mob:isAlly() and mob:isAlive() then
            xi.ally.startAssist(mob, xi.ally.ASSIST_PLAYER)
        end
    end
end
