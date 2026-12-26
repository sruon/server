-----------------------------------
-- Instance class: Doomvoid
--
-- The Sandworm brings the players here, see xi.sandworm.
-- Beating the NM does not end the run. Players stay until the time runs out.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

-- The wikis only say it is rare. It was in none of ten captured runs.
local lambtonWormChance = 10

---@class TInstanceDoomvoid : TInstance
InstanceDoomvoid = InstanceDoomvoid or Instance:extend()

function InstanceDoomvoid:onCreated(instance)
    local mobs = zones[instance:getZone():getID()].mob
    local nm   = math.randomInt(1, 100) <= lambtonWormChance and mobs.LAMBTON_WORM or mobs.DOOMVOID_NM

    SpawnMob(nm, instance)
end

function InstanceDoomvoid:onFirstEnter(player, instance)
    player:messageSpecial(zones[player:getZoneID()].text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
end
