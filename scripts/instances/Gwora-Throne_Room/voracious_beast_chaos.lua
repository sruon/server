-----------------------------------
-- The Voracious Beast (Chaos)
--
-- Once he is low, Chaos heals himself and begins to use Black Sanctus. Whoever fights at the side of the players steps in front
-- of it, falls, and leaves a Profane Circle. He takes next to no damage while one stands. Then the next one joins.
-- TODO: Black Sanctus as a skill of his, and what it does to players when nobody steps in
-- TODO: Everyone needs a Prime Weapon of the second stage, to get in and for the last hit
-----------------------------------
local ID = zones[xi.zone.GWORA_THRONE_ROOM]
-----------------------------------
local content = InstanceVoraciousBeast:new()

content.steps =
{
    { name = 'chaos' },
}

-- Who joins once the ones before are down, and how many seconds later.
local helpers =
{
    { group = 'cornelia', after = 3   },
    { group = 'ragelise', after = 10  },
    { group = 'lehko',    after = 30  },
    { group = 'fickblix', after = 180 }, -- Capture needed (166 and 455 seconds in two runs)
    { group = 'luzaf',    after = 30  },
}

local healsAtHPP    = 25
local firstSanctus  = 4
local sanctusEvery  = 150  -- Capture needed (104 to 180 seconds after the next one joined)
local damageTaken   = -9500 -- Capture needed

local function getHelpers(instance)
    local up = {}
    for _, mob in pairs(instance:getMobs()) do
        if mob:isAlly() and mob:isAlive() then
            table.insert(up, mob)
        end
    end

    return up
end

local function useBlackSanctus(instance)
    local up = getHelpers(instance)
    for _, mob in ipairs(up) do
        mob:showText(mob, ID.text.HELPER_STEPS_IN + mob:getID() - ID.mob.HELPER_OFFSET)
        mob:setLocalVar('steppedIn', 1)
        mob:setHP(0)
    end

    if #up > 0 then
        instance:spawnGroup('circles', #up)
    end
end

function content:onCreated(instance, leader)
    instance:getData().joined = 0
end

function content:onTick(instance, elapsed)
    local data  = instance:getData()
    local chaos = GetMobByID(ID.mob.CHAOS, instance)
    if not chaos or not data.beganAt then
        return
    end

    if not data.sanctusAt and chaos:getHPP() <= healsAtHPP then
        chaos:setHP(chaos:getMaxHP())
        chaos:showText(chaos, ID.text.IN_THE_NAME_OF_CHAOS)
        data.sanctusAt = elapsed + firstSanctus
    elseif data.sanctusAt == elapsed then
        useBlackSanctus(instance)
        data.sanctusAt = elapsed + sanctusEvery
    end

    chaos:setMod(xi.mod.DMG, self:isAnyAlive(instance, { 'Profane_Circle' }) and damageTaken or 0)

    local following = helpers[data.joined + 1]
    if data.joinsAt == elapsed then
        data.joinsAt = nil
        data.joined  = data.joined + 1

        for _, mobId in ipairs(instance:spawnGroup(following.group)) do
            local mob = GetMobByID(mobId, instance)
            if mob then
                mob:showText(mob, ID.text.HELPER_JOINS + mobId - ID.mob.HELPER_OFFSET - 1)
            end
        end
    elseif
        following and
        not data.joinsAt and
        #getHelpers(instance) == 0
    then
        data.joinsAt = elapsed + following.after
    end
end

function content:onMobDefeated(instance, mob)
    if mob:isAlly() and mob:getLocalVar('steppedIn') == 0 then
        mob:showText(mob, ID.text.HELPER_FALLS + mob:getID() - ID.mob.HELPER_OFFSET)
    end
end

return content
