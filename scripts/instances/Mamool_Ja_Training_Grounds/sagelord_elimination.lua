-----------------------------------
-- Assault: Sagelord Elimination
-- !instance 66 sagelord_elimination
-- Objective: Defeat Sagelord Molaal Ja
-- https://ffxiclopedia.fandom.com/wiki/Sagelord_Elimination
--
-- He runs off each time he has lost some HP, past his trainees, and warps out near the end. That is the win.
-- Capture needed. This is from the wikis.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

local sagelord   = 'Sagelord_Molaal_Ja'
local runsEach   = 20 -- Percent
local leavesAt   = 15
local runSpeed   = 120
local runSeconds = 20

function content:onMobSpawn(instance, mob)
    if mob:getName() == sagelord then
        mob:setUnkillable(true)
        mob:setLocalVar('runsAt', 100 - runsEach)
        mob:setLocalVar('speed', mob:getBaseSpeed())
    end
end

function content:onTick(instance, elapsed)
    local mob = self:findAll(instance, sagelord)[1]
    if mob:getLocalVar('hasLeft') == 1 then
        return
    end

    if mob:getHPP() <= leavesAt then
        mob:setLocalVar('hasLeft', 1)
        mob:disengage()
        mob:setAllegiance(xi.allegiance.PLAYER)

        for line = 0, 2 do
            mob:showText(mob, ID.text.SAGELORD_OFFSET + line)
        end

        mob:independentAnimation(mob, xi.magic.spell.WARP, 0)
        mob:timer(5000, function(mobArg)
            DespawnMob(mobArg:getID(), instance)
            instance:complete()
        end)

        return
    end

    if mob:getLocalVar('runsUntil') > 0 then
        if elapsed >= mob:getLocalVar('runsUntil') then
            mob:setLocalVar('runsUntil', 0)
            mob:setBaseSpeed(mob:getLocalVar('speed'))
        end
    elseif mob:isEngaged() and mob:getHPP() <= mob:getLocalVar('runsAt') then
        local trainee = utils.randomEntry(self:findAll(instance, 'Mamool_Ja_Trainee')):getSpawnPos()

        mob:setLocalVar('runsAt', mob:getHPP() - runsEach)
        mob:setLocalVar('runsUntil', elapsed + runSeconds)
        for _, player in pairs(instance:getChars()) do
            mob:resetEnmity(player)
        end

        mob:disengage()
        mob:setBaseSpeed(runSpeed)
        mob:pathTo(trainee.x, trainee.y, trainee.z, bit.bor(xi.path.flag.RUN, xi.path.flag.SCRIPT))
    end
end

return content
