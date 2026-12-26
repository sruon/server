-----------------------------------
-- Assault: Defuse the Threat
-- !instance 56 defuse_the_threat
-- Objective: Clear the mine fields
-- https://wiki.ffo.jp/html/8593.html
--
-- Fifteen mines are hidden. The detector ticks near one, and its fuse is lit. It has to be found and defused before it blows up.
-- It is over when none is left, and lost when none was defused.
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------
local content = InstanceAssault:new()

local fuse       = 34 -- Seconds in the captures
local lightsFrom = 15
local blastRange = 10
local damage     = 50
local ticksEach  = 5

-- Yalms, and how the detector sounds.
local ticks =
{
    { 2, ID.text.MINE_DETECTOR_OFFSET + 5 },
    { 8, ID.text.MINE_DETECTOR_OFFSET + 4 },
    { 15, ID.text.MINE_DETECTOR_OFFSET + 3 },
    { 20, ID.text.MINE_DETECTOR_OFFSET + 2 },
}

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.defused = 0
    data.mines   = {}
    data.sounds  = {}

    self:scatter(instance, 'Qiqirn_Mine', 'mines')
    for _, mine in ipairs(self:findAll(instance, 'Qiqirn_Mine')) do
        data.mines[mine:getID()] = { blowsAt = nil }
    end
end

local function finishWhenClear(instance)
    local data = instance:getData()
    if next(data.mines) then
        return
    end

    if data.defused > 0 then
        instance:complete()
    else
        instance:fail()
    end
end

local function blowUp(instance, mine)
    mine:setStatus(xi.status.NORMAL)
    mine:entityAnimationPacket('mai1')
    mine:timer(3000, function(mineArg)
        mineArg:setStatus(xi.status.DISAPPEAR)
    end)

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.MINE_OFFSET + 1)
        if player:isAlive() and player:checkDistance(mine) < blastRange then
            player:takeDamage(damage)
        end
    end
end

-- The detector ticks when it sounds different, and every few seconds.
local function listen(player, mine, elapsed)
    local sounds   = mine:getInstance():getData().sounds
    local distance = player:checkDistance(mine)
    for _, tick in ipairs(ticks) do
        if distance <= tick[1] then
            if sounds[player:getID()] ~= tick[2] or elapsed % ticksEach == 0 then
                sounds[player:getID()] = tick[2]
                player:messageSpecial(tick[2])
            end

            return
        end
    end
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    for mineId, state in pairs(data.mines) do
        local mine    = GetNPCByID(mineId, instance)
        local isFound = false

        for _, player in pairs(instance:getChars()) do
            local distance = player:checkDistance(mine)
            if not state.blowsAt and distance <= lightsFrom then
                state.blowsAt = elapsed + fuse
                player:messageSpecial(ID.text.MINE_DETECTOR_OFFSET + 1)
                player:messageSpecial(ID.text.MINE_OFFSET)
            end

            if state.blowsAt then
                listen(player, mine, elapsed)
            end

            isFound = isFound or distance <= ticks[1][1]
        end

        if state.blowsAt and elapsed >= state.blowsAt then
            data.mines[mineId] = nil
            blowUp(instance, mine)
        else
            local status = isFound and xi.status.NORMAL or xi.status.DISAPPEAR
            if mine:getStatus() ~= status then
                mine:setStatus(status)
            end
        end
    end

    finishWhenClear(instance)
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()
    if not data.mines[npc:getID()] then
        return
    end

    data.mines[npc:getID()] = nil
    data.defused            = data.defused + 1
    npc:setStatus(xi.status.DISAPPEAR)
    player:messageSpecial(ID.text.MINE_OFFSET + 2)
    finishWhenClear(instance)
end

-- 3,000 for six in the captures.
function content:getPoints(instance)
    return math.floor((1800 + 200 * instance:getData().defused) / 3)
end

return content
