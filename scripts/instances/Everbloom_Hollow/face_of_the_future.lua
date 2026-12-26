-----------------------------------
-- Quest: Face of the Future
-- https://ffxiclopedia.fandom.com/wiki/Face_of_the_Future
--
-- Only the colossus has to fall. The tombstones protect it, and come back once all of them are gone.
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest      = xi.quest.id.crystalWar.FACE_OF_THE_FUTURE
content.var        = 'Prog'
content.before     = 4
content.after      = 5
content.mustLive   = { 'Excenmille', 'Maxcimille', 'Bostillette' }
content.alliesWait = 60

content.steps =
{
    { name = 'colossus' },
}

local protection  = -1250 -- For each tombstone. Capture needed
local joinsAtHPP  = 50    -- Capture needed
local returnAfter = 20    -- Capture needed

local function countTombstones(instance)
    local count = 0
    for _, mob in pairs(instance:getMobs()) do
        if mob:getName() == 'Tombstone' and mob:isAlive() then
            count = count + 1
        end
    end

    return count
end

function content:onStep(instance, step)
    instance:spawnGroup('tombstones')
end

function content:onTick(instance, elapsed)
    local data       = instance:getData()
    local tombstones = countTombstones(instance)
    local colossus   = GetMobByID(self:getStepMobs(instance)[1], instance)
    if not colossus then
        return
    end

    colossus:setMod(xi.mod.DMG, protection * tombstones)

    if tombstones == 0 and not data.returnAt then
        colossus:showText(colossus, ID.text.GO_FORTH_STONE_LEGION)
        data.returnAt = elapsed + returnAfter
    elseif data.returnAt == elapsed then
        instance:spawnGroup('tombstones')
        data.returnAt = nil
    end

    if not data.hasJoined and colossus:getHPP() < joinsAtHPP then
        data.hasJoined = true

        for _, mobId in ipairs(instance:spawnGroup('bostillette')) do
            local bostillette = GetMobByID(mobId, instance)
            if bostillette then
                bostillette:showText(bostillette, ID.text.BOSTILLETTE_REPORTING)
            end
        end
    end
end

return content
