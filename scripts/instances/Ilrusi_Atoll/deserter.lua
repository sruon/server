-----------------------------------
-- Assault: Deserter
-- !instance 55 deserter
-- Objective: Locate the agents
-- https://wiki.ffo.jp/html/8572.html
--
-- Twelve deserters. A critical hit can knock the weapon out of the hands of one, and then they give up. Killing one pays less.
-- Raubahn ends it once there is one of either.
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

local askEvent     = 103
local deserters    = 12
local disarmChance = 10 -- Percent of critical hits. Capture needed.

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.disarmed = 0
    data.killed   = 0
    data.isUp     = false
end

function content:onFirstEnter(player, instance)
    if not instance:getData().isUp then
        instance:getData().isUp = true
        instance:spawnGroup('agents')
    end
end

local function isDeserter(mob)
    return string.find(mob:getName(), 'LAMIA$') or string.find(mob:getName(), 'MERROW$')
end

local function finishWhenClear(instance)
    local data = instance:getData()
    if data.disarmed + data.killed == deserters then
        instance:complete()
    end
end

function content:onMobSpawn(instance, mob)
    if not isDeserter(mob) then
        return
    end

    mob:addListener('CRITICAL_TAKE', 'DESERTER_DISARMED', function(mobArg)
        if
            mobArg:getLocalVar('isDisarmed') == 1 or
            math.randomInt(1, 100) > disarmChance
        then
            return
        end

        local data = instance:getData()
        data.disarmed = data.disarmed + 1
        mobArg:setLocalVar('isDisarmed', 1)
        mobArg:setUnkillable(true)
        mobArg:showText(mobArg, ID.text.TARGET_DISARMED)

        -- The hit is still being dealt.
        mobArg:timer(100, function(mobArg2)
            for _, player in pairs(instance:getChars()) do
                mobArg2:resetEnmity(player)
            end

            mobArg2:disengage()
            mobArg2:setAllegiance(xi.allegiance.PLAYER)
            mobArg2:setStatus(xi.status.NORMAL)
            mobArg2:setMobMod(xi.mobMod.NO_MOVE, 1)
            finishWhenClear(instance)
        end)
    end)
end

function content:onMobDefeated(instance, mob)
    if isDeserter(mob) then
        instance:getData().killed = instance:getData().killed + 1
        finishWhenClear(instance)
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()

    if npc:getLocalVar('isDisarmed') == 1 then
        player:messageSpecial(ID.text.TARGET_SURRENDERED)
    elseif npc:getName() == 'Raubahn' then
        if instance:completed() then
            npc:showText(npc, ID.text.RAUBAHN_OFFSET + 5)
        elseif data.disarmed + data.killed > 0 then
            player:startEvent(askEvent)
        else
            npc:showText(npc, ID.text.RAUBAHN_OFFSET + math.randomInt(0, 1))
        end
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    if csid == askEvent and option == 1 and not instance:completed() then
        npc:showText(npc, ID.text.RAUBAHN_OFFSET + 2)
        npc:showText(npc, ID.text.RAUBAHN_OFFSET + 3)
        instance:complete()
    end
end

-- 1,700 for four disarmed and five killed in the capture.
function content:getPoints(instance)
    local data = instance:getData()
    return math.floor((300 * data.disarmed + 100 * data.killed) / 3)
end

return content
