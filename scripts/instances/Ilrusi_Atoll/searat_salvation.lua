-----------------------------------
-- Assault: Searat Salvation
-- !instance 55 searat_salvation
-- Objective: Save the Qiqirn divers
-- https://ffxiclopedia.fandom.com/wiki/Searat_Salvation
--
-- Five divers go after whoever talks to them. When an orobon comes near they run, and have to be found again.
-- The chief ends it once there is one with him, and it pays for each.
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

local fears     = 15 -- Capture needed
local runsFor   = 12
local runSpeed  = 80
local walkSpeed = 50
local arrivesAt = 8

local function getAfraid(instance, diver)
    for _, orobon in ipairs(content:findAll(instance, 'Giant_Orobon')) do
        if orobon:checkDistance(diver) < fears then
            return orobon
        end
    end
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.divers  = {}
    data.arrived = 0

    for _, diver in ipairs(self:findAll(instance, 'Qiqirn_Diver')) do
        diver:initNpcAi()
        data.divers[diver:getID()] = {}
    end

    for index, orobon in ipairs(self:findAll(instance, 'Giant_Orobon')) do
        orobon:initNpcAi()
        orobon:pathThrough(instance:getPlaces(fmt('patrol_{}', index)), xi.path.flag.PATROL)
    end
end

function content:onTick(instance, elapsed)
    local data  = instance:getData()
    local chief = self:findAll(instance, 'Qiqirn_Chief_Diver')[1]

    for diverId, state in pairs(data.divers) do
        local diver  = GetNPCByID(diverId, instance)
        local player = state.follows and GetPlayerByID(state.follows)
        local orobon = getAfraid(instance, diver)

        if state.isThere then
            state.follows = nil
        elseif state.runsUntil then
            if elapsed >= state.runsUntil then
                state.runsUntil = nil
                diver:setBaseSpeed(walkSpeed)
                diver:clearPath()
            end
        elseif orobon then
            state.follows   = nil
            state.isLost    = true
            state.runsUntil = elapsed + runsFor
            diver:showText(diver, ID.text.DIVER_OFFSET + 3)
            diver:setBaseSpeed(runSpeed)
            diver:pathTo(
                2 * diver:getXPos() - orobon:getXPos() + math.randomInt(-20, 20),
                diver:getYPos(),
                2 * diver:getZPos() - orobon:getZPos() + math.randomInt(-20, 20),
                bit.bor(xi.path.flag.RUN, xi.path.flag.SCRIPT))
        elseif diver:checkDistance(chief) < arrivesAt then
            state.isThere = true
            data.arrived  = data.arrived + 1
            diver:clearPath()
            diver:showText(diver, ID.text.DIVER_OFFSET + 5)
        elseif player and player:getInstance() then
            self:walkAfter(diver, player, 3)
        end
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()

    if npc:getName() == 'Qiqirn_Diver' then
        local state = data.divers[npc:getID()]
        if state.isThere then
            npc:showText(npc, ID.text.DIVER_OFFSET + 6)
        elseif state.runsUntil then
            state.runsUntil = nil
            state.follows   = player:getID()
            npc:setBaseSpeed(walkSpeed)
            npc:clearPath()
            npc:showText(npc, ID.text.DIVER_OFFSET + 4)
        else
            npc:showText(npc, ID.text.DIVER_OFFSET + (state.isLost and 2 or 0))
            state.follows = player:getID()
        end
    elseif npc:getName() == 'Qiqirn_Chief_Diver' then
        if data.arrived == 0 then
            npc:showText(npc, ID.text.CHIEF_DIVER_OFFSET)
        else
            npc:showText(npc, ID.text.CHIEF_DIVER_OFFSET + (data.arrived == 5 and 2 or 1))
            if not instance:completed() then
                instance:complete()
            end
        end
    end
end

-- 3,000 for four in the capture.
function content:getPoints(instance)
    return math.floor((1000 + 500 * instance:getData().arrived) / 3)
end

return content
