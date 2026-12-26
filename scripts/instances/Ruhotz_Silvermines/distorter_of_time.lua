-----------------------------------
-- Mission: Distorter of Time
-- https://ffxiclopedia.fandom.com/wiki/Distorter_of_Time
--
-- Cait Sith Ceithir calls Atomos from time to time. It drains everyone, hands that over, and is gone.
-- TODO: Soul Vacuum and Soul Infusion
-----------------------------------
local content = InstanceCrystalWar:new()

content.mission       = xi.mission.id.wotg.DISTORTER_OF_TIME
content.var           = 'Status'
content.before        = 0
content.after         = 1
content.isKeyTomorrow = true
content.mustLive      = { 'Lilisette' }
content.alliesWait    = 150

content.steps =
{
    { name = 'cait_sith' },
}

local atomosEvery = 90 -- Capture needed (once in a run of 92 seconds)
local atomosStays = 15

function content:onTick(instance, elapsed)
    local beganAt = instance:getData().beganAt
    if not beganAt or elapsed == beganAt then
        return
    end

    local since = (elapsed - beganAt) % atomosEvery
    if since == 0 then
        instance:spawnGroup('atomos')
    elseif since == atomosStays then
        for _, mob in pairs(instance:getMobs()) do
            if mob:getName() == 'Atomos' and mob:isAlive() then
                DespawnMob(mob:getID(), instance)
            end
        end
    end
end

return content
