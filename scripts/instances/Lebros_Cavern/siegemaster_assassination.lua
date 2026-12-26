-----------------------------------
-- Assault: Siegemaster Assassination
-- !instance 63 siegemaster_assassination
-- Objective: Assassinate Borgerlur
-- https://ffxiclopedia.fandom.com/wiki/Siegemaster_Assassination
--
-- One of the eight Old Trolls is Borgerlur. The others come back when they fall.
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------
local content = InstanceAssault:new()

function content:onCreated(instance, leader)
    instance:getData().borgerlur = utils.randomEntry(self:findAll(instance, 'Old_Troll')):getID()
end

function content:onMobDefeated(instance, mob)
    if mob:getID() ~= instance:getData().borgerlur then
        return
    end

    mob:showText(mob, ID.text.BORGERLUR)

    for _, troll in ipairs(self:findAll(instance, 'Old_Troll')) do
        if troll:getID() ~= mob:getID() then
            DespawnMob(troll:getID(), instance)
        end
    end

    instance:complete()
end

return content
