-----------------------------------
-- Quest: Blood of Heroes
-- https://ffxiclopedia.fandom.com/wiki/Blood_of_Heroes
--
-- Only Kingslayer Doggvdegg has to fall, and Excenmille must not.
-- TODO: Excenmille's horn and tonic
-----------------------------------
local ID = zones[xi.zone.GHOYUS_REVERIE]
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest         = xi.quest.id.crystalWar.BLOOD_OF_HEROES
content.var           = 'Prog'
content.before        = 3
content.after         = 4
content.isKeyTomorrow = true
content.mustLive      = { 'Excenmille' }
content.alliesWait    = 150

content.steps =
{
    { name = 'doggvdegg' },
}

function content:onFail(instance)
    if not self:isAnyAlive(instance, self.mustLive) then
        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(ID.text.EXCENMILLE_FALLEN)
        end
    end
end

return content
