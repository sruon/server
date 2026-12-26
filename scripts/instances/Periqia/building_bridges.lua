-----------------------------------
-- Assault: Building Bridges
-- !instance 56 building_bridges
-- Objective: Activate the bridge
-- https://ffxiclopedia.fandom.com/wiki/Building_Bridges
--
-- Four switches, and Lamiae who walk around. One who sees someone comes after them, and sends them back to the start.
-- Each only sees the one she is after.
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------
local content = InstanceAssault:new()

local caughtEvent = 103
local switches    = 4
local light       = { OFF = 4, ON = 5 }

local seesFrom  = 12 -- Capture needed
local losesFrom = 25 -- Capture needed
local catchesAt = 5

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.lifted = 0
    data.after  = {}
    data.lamiae = {}

    for _, npc in pairs(instance:getNpcs()) do
        if string.find(npc:getName(), '^Lamia_') then
            table.insert(data.lamiae, npc:getID())
            npc:initNpcAi()
        end
    end

    table.sort(data.lamiae)
end

local function isSeen(lamia, player)
    return player:isAlive() and
        player:getLocalVar('isCaught') == 0 and
        lamia:checkDistance(player) < seesFrom and
        lamia:isFacing(player) and
        lamia:canSee(player)
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    for index, lamiaId in ipairs(data.lamiae) do
        local lamia  = GetNPCByID(lamiaId, instance)
        local player = data.after[lamiaId] and GetPlayerByID(data.after[lamiaId])

        if player then
            local distance = lamia:checkDistance(player)
            if
                not player:getInstance() or
                player:getLocalVar('isCaught') == 1 or
                distance > losesFrom
            then
                data.after[lamiaId] = nil
                lamia:clearPath()
            elseif distance <= catchesAt then
                data.after[lamiaId] = nil
                lamia:clearPath()
                player:setLocalVar('isCaught', 1)
                player:messageSpecial(ID.text.LAMIA_FINDS)
                player:startEvent(caughtEvent)
            else
                self:walkAfter(lamia, player, catchesAt)
            end
        else
            for _, other in pairs(instance:getChars()) do
                if isSeen(lamia, other) then
                    data.after[lamiaId] = other:getID()
                    lamia:clearPath()
                    other:messageSpecial(ID.text.LAMIA_LOOKS)
                    break
                end
            end

            if not data.after[lamiaId] and not lamia:isFollowingPath() then
                lamia:pathThrough(instance:getPlaces(fmt('patrol_{}', index)), xi.path.flag.PATROL)
            end
        end
    end
end

function content:onEventUpdate(player, csid, option, npc)
    if csid == caughtEvent then
        return self:warpTo(player, 'start')
    end
end

function content:onEventFinish(player, csid, option, npc)
    if csid == caughtEvent then
        player:setLocalVar('isCaught', 0)
    end
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Bridge_Switch' then
        return
    end

    if npc:getLocalVar('isOn') == 1 then
        player:messageSpecial(ID.text.SWITCH_OFFSET + 1)
        return
    end

    local instance = npc:getInstance()
    local data     = instance:getData()
    data.lifted = data.lifted + 1
    npc:setLocalVar('isOn', 1)
    npc:setAnimationSub(light.ON)
    player:messageSpecial(ID.text.SWITCH_OFFSET + (data.lifted == switches and 2 or 0))

    if data.lifted == switches then
        instance:complete()
    end
end

return content
