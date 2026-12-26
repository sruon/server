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

function InstanceVoraciousBeast:onTick(instance, elapsed)
    self:letAlliesFight(instance, elapsed)
end
