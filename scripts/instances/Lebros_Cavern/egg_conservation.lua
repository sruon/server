-----------------------------------
-- Assault: Egg Conservation
-- !instance 63 egg_conservation
-- Objective: Drive out the hunters
-- https://ffxiclopedia.fandom.com/wiki/Egg_Conservation
--
-- Fifteen Qiqirn have to fall while they go for the nests. The females stay on their eggs, the males help.
-- Males faint when they are half gone. Each female that faints costs points, and it is lost when all of them did.
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------
local content = InstanceAssault:new()

local hunters   = 15
local arrives   = 45 -- Seconds until the first are seen in the capture
local sendsEach = 15 -- Capture needed
local seesFrom  = 12
local helpsFrom = 20

local function isMale(apkallu)
    return apkallu:getID() < ID.mob.FEMALE_APKALLU
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.down    = 0
    data.fainted = 0
end

function content:onMobSpawn(instance, mob)
    if mob:getName() ~= 'Lebros_Apkallu' then
        return
    end

    mob:setUnkillable(true)
    mob:setMobMod(xi.mobMod.NO_MOVE, isMale(mob) and 0 or 1)
    mob:setAutoAttackEnabled(isMale(mob))
    mob:setMobAbilityEnabled(isMale(mob))
end

local function faint(instance, apkallu)
    local data = instance:getData()

    -- Nobody attacks an NPC.
    apkallu:setLocalVar('fainted', 1)
    apkallu:disengage()
    apkallu:setAllegiance(xi.allegiance.MOB)
    apkallu:setStatus(xi.status.NORMAL)
    apkallu:setAnimation(xi.animation.DEATH)
    apkallu:setAutoAttackEnabled(false)
    apkallu:setMobMod(xi.mobMod.NO_MOVE, 1)

    for _, mob in ipairs(content:findAll(instance, 'Qiqirn_Eggler')) do
        mob:clearEnmityForEntity(apkallu)
    end

    if not isMale(apkallu) then
        data.fainted = data.fainted + 1
    end

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.EGGS_OFFSET + (isMale(apkallu) and 7 or 8))
    end
end

function content:onTick(instance, elapsed)
    local data    = instance:getData()
    local females = 0
    local nest

    for _, apkallu in ipairs(self:findAll(instance, 'Lebros_Apkallu')) do
        if apkallu:getLocalVar('fainted') == 0 then
            if apkallu:getHPP() <= (isMale(apkallu) and 50 or 1) then
                faint(instance, apkallu)
            elseif not isMale(apkallu) then
                females = females + 1
                nest    = nest or apkallu:getPos()
            elseif not apkallu:isEngaged() then
                for _, hunter in ipairs(self:findAll(instance, 'Qiqirn_Eggler')) do
                    if hunter:isAlive() and hunter:checkDistance(apkallu) < helpsFrom then
                        apkallu:engage(hunter:getTargID())
                        break
                    end
                end
            end
        end
    end

    if females == 0 then
        instance:fail()
        return
    end

    if elapsed >= arrives and elapsed % sendsEach == 0 then
        instance:spawnGroup('egglers', math.randomInt(1, 2))
    end

    local hunterIds = {}
    for _, hunter in ipairs(self:findAll(instance, 'Qiqirn_Eggler')) do
        table.insert(hunterIds, hunter:getID())
    end

    self:march(instance, hunterIds, nest, seesFrom)
end

function content:onMobDefeated(instance, mob)
    if mob:getName() ~= 'Qiqirn_Eggler' then
        return
    end

    local data = instance:getData()
    data.down = data.down + 1
    if data.down < hunters then
        return
    end

    for _, hunter in ipairs(self:findAll(instance, 'Qiqirn_Eggler')) do
        DespawnMob(hunter:getID(), instance)
    end

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.EGGS_OFFSET + 6)
    end

    instance:complete()
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Rhap_Nelhah' then
        return
    end

    local down = npc:getInstance():getData().down
    if down == 0 then
        npc:showText(npc, ID.text.EGGS_OFFSET)
        npc:showText(npc, ID.text.EGGS_OFFSET + 1)
    elseif down >= hunters then
        npc:showText(npc, ID.text.EGGS_OFFSET + 5)
    else
        npc:showText(npc, ID.text.EGGS_OFFSET + 2 + math.floor(down / 5))
    end
end

-- 4,000 without a loss in the capture.
function content:getPoints(instance)
    return math.floor((4000 - 400 * instance:getData().fainted) / 3)
end

return content
