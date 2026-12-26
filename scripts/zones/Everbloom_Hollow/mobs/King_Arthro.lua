-----------------------------------
-- Area: Everbloom Hollow
--  Mob: King Arthro (Sandworm)
-- https://wiki.ffo.jp/html/6366.html, and three captured fights
--
-- A hit or a spell does 1 damage. Critical hits, magic bursts and skillchains do all of theirs, and water heals him.
-- Each Bubble Shower brings a Knight Crab, up to twelve. They heal him with Water IV, and fall with him.
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
---@type TMobEntity
local entity = {}

local crabDelay = 4000

-- How often he cast each in the captures.
local spells =
{
    { id = xi.magic.spell.POISONGA_II, weight = 53 },
    { id = xi.magic.spell.WATERGA_IV,  weight = 38 },
    { id = xi.magic.spell.DROWN,       weight = 19 },
    { id = xi.magic.spell.ENWATER,     weight = 11 },
}

entity.onMobInitialize = function(mob)
    mob:addImmunity(xi.immunity.POISON)
    mob:addImmunity(xi.immunity.DARK_SLEEP)
    mob:addImmunity(xi.immunity.LIGHT_SLEEP)
    mob:addImmunity(xi.immunity.SILENCE)
    mob:addImmunity(xi.immunity.TERROR)
    mob:addImmunity(xi.immunity.PETRIFY)
    mob:setMod(xi.mod.WATER_ABSORB, 100)

    mob:addListener('WEAPONSKILL_STATE_EXIT', 'KING_ARTHRO_CRABS', function(king, skillId, wasExecuted)
        if
            not wasExecuted or
            skillId ~= xi.mobSkill.BUBBLE_SHOWER_1
        then
            return
        end

        king:timer(crabDelay, function(kingArg)
            local instance = kingArg:getInstance()
            local target   = kingArg:getTarget()
            if
                not instance or
                not target or
                not kingArg:isAlive()
            then
                return
            end

            for _, crabId in ipairs(instance:spawnGroup('knight_crabs', 1)) do
                local crab = GetMobByID(crabId, instance)
                if crab then
                    crab:setPos(kingArg:getPos())
                    crab:updateEnmity(target)
                end
            end
        end)
    end)
end

entity.onMobSpellChoose = function(mob, target, spellId)
    local roll = math.randomInt(1, 121)
    for _, spell in ipairs(spells) do
        roll = roll - spell.weight
        if roll <= 0 then
            return spell.id
        end
    end
end

entity.onMobDeath = function(mob, player, optParams)
    local instance = mob:getInstance()
    if not instance then
        return
    end

    for crabId = ID.mob.KNIGHT_CRAB_OFFSET, ID.mob.KNIGHT_CRAB_OFFSET + 11 do
        local crab = GetMobByID(crabId, instance)
        if crab and crab:isAlive() then
            crab:setHP(0)
        end
    end
end

return entity
