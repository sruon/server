-----------------------------------
-- Area: Zhayolm Remnants
-- MOB: Mamool Ja Strapper (BST)
-----------------------------------
-- mixins = { require('scripts/mixins/master') }
-----------------------------------

---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
--[[
    local mobID    = mob:getID()
    local instance = mob:getInstance()

    if mobID >= 17076360 then
        mob:setPet(GetMobByID(mobID + 2, instance))
    else
        mob:setPet(GetMobByID(mobID + 4, instance))
    end
]]
end

return entity
