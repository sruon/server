-----------------------------------
-- Area: Everbloom Hollow
--  Mob: Knight Crab (King Arthro add)
--
-- It fights the players, and only casts Water IV, on King Arthro. That was about every 40 seconds in the captures.
-- TODO: It may run back to him when it is pulled away
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:addImmunity(xi.immunity.DARK_SLEEP)
    mob:addImmunity(xi.immunity.LIGHT_SLEEP)
    mob:addImmunity(xi.immunity.SILENCE)
    mob:addImmunity(xi.immunity.TERROR)
    mob:addImmunity(xi.immunity.PETRIFY)
    mob:addImmunity(xi.immunity.PLAGUE)
    mob:setMobMod(xi.mobMod.SKIP_ALLEGIANCE_CHECK, 1)
end

entity.onMobSpellChoose = function(mob, target, spellId)
    local king = GetMobByID(ID.mob.DOOMVOID_NM, mob:getInstance())
    if king and king:isAlive() then
        return xi.magic.spell.WATER_IV, king
    end
end

return entity
