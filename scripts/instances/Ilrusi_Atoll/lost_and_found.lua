-----------------------------------
-- Assault: Lost and Found
-- !instance 55 lost_and_found
-- Objective: Find the ring
-- https://ffxiclopedia.fandom.com/wiki/Lost_and_Found
--
-- Ten spots only show to someone who stands on them. One has the ring, three have a clue, and the others are trouble or nothing.
-- Tian Tian follows, and feels how near the next one is. With clues she says who is nearest to the ring, where it is, and how far.
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

local reach = 2

-- Capture needed for how many there are of each.
local finds = { 'RING', 'CLUE', 'CLUE', 'CLUE', 'CRAB', 'CRAB', 'CRAB', 'WEED', 'WEED', 'NOTHING' }

-- Yalms, and what Tian Tian says. Capture needed for the yalms.
local readings =
{
    { 5, ID.text.TIAN_TIAN_READING },
    { 15, ID.text.TIAN_TIAN_READING + 1 },
    { 30, ID.text.TIAN_TIAN_READING + 2 },
    { 50, ID.text.TIAN_TIAN_READING + 3 },
    { math.huge, ID.text.TIAN_TIAN_READING + 4 },
}

local clueLines = { ID.text.CLUE_OFFSET + 1, ID.text.CLUE_OFFSET + 2, ID.text.CLUE_OFFSET + 3 }

function content:onCreated(instance, leader)
    local data   = instance:getData()
    local places = utils.shuffle(instance:getPlaces('clues'))
    data.spots = {}
    data.clues = 0

    self:findAll(instance, 'Tian_Tian')[1]:initNpcAi()

    for index, find in ipairs(finds) do
        local spot = self:findAll(instance, fmt('qm{}', index + 5))[1]
        spot:setPos(places[index])
        spot:setStatus(xi.status.DISAPPEAR)
        data.spots[spot:getID()] = find
        if find == 'RING' then
            data.ring = spot:getID()
        end
    end
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    for spotId in pairs(data.spots) do
        local spot   = GetNPCByID(spotId, instance)
        local status = xi.status.DISAPPEAR
        for _, player in pairs(instance:getChars()) do
            if player:checkDistance(spot) < reach then
                status = xi.status.NORMAL
            end
        end

        if spot:getStatus() ~= status then
            spot:setStatus(status)
        end
    end

    local leader = data.leader and GetPlayerByID(data.leader)
    if leader and leader:getInstance() and not data.isReading then
        self:walkAfter(self:findAll(instance, 'Tian_Tian')[1], leader, 3)
    end
end

local function read(instance, tianTian)
    local data    = instance:getData()
    local ring    = GetNPCByID(data.ring, instance)
    local nearest = math.huge
    for spotId in pairs(data.spots) do
        nearest = math.min(nearest, tianTian:checkDistance(GetNPCByID(spotId, instance)))
    end

    for _, reading in ipairs(readings) do
        if nearest <= reading[1] then
            tianTian:showText(tianTian, reading[2])
            break
        end
    end

    if data.clues == 0 then
        tianTian:showText(tianTian, ID.text.TIAN_TIAN_READING + 9)
        return
    end

    local closest
    for _, player in pairs(instance:getChars()) do
        if not closest or player:checkDistance(ring) < closest:checkDistance(ring) then
            closest = player
        end
    end

    tianTian:messageName(ID.text.TIAN_TIAN_READING + 10, closest)

    if data.clues >= 2 then
        tianTian:showText(tianTian, ID.text.TIAN_TIAN_READING + 11, math.floor(tianTian:getWorldAngle(ring) / 32 + 0.5) % 8)
    end

    if data.clues >= 3 then
        tianTian:showText(tianTian, ID.text.TIAN_TIAN_READING + 13, tianTian:checkDistance(ring))
    end
end

local function search(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()
    local tianTian = content:findAll(instance, 'Tian_Tian')[1]
    local find     = data.spots[npc:getID()]

    data.spots[npc:getID()] = nil
    npc:setStatus(xi.status.DISAPPEAR)

    if find == 'RING' then
        player:messageSpecial(ID.text.CLUE_OFFSET)
        tianTian:showText(tianTian, ID.text.TIAN_TIAN_READING + 14)
        instance:complete()
    elseif find == 'CLUE' then
        data.clues = data.clues + 1
        player:messageSpecial(clueLines[data.clues])
        player:messageSpecial(ID.text.CLUE_OFFSET + 4, data.clues)
        tianTian:showText(tianTian, ID.text.TIAN_TIAN_CLUE_OFFSET)
    elseif find == 'CRAB' then
        player:messageSpecial(ID.text.CLUE_OFFSET + 5)
        local crab = GetMobByID(instance:spawnGroup('crabs', 1)[1] or 0, instance)
        if crab then
            crab:setPos(npc:getXPos(), npc:getYPos(), npc:getZPos())
            crab:updateEnmity(player)
        end
    elseif find == 'WEED' then
        player:messageSpecial(ID.text.CLUE_OFFSET + 6)
        player:addStatusEffect(xi.effect.WEIGHT, { power = 50, duration = 60, origin = player })
    else
        player:messageSpecial(ID.text.CLUE_OFFSET + 7)
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()

    if data.spots[npc:getID()] then
        search(player, npc)
    elseif npc:getName() == 'Tian_Tian' then
        if not data.leader then
            data.leader = player:getID()
            npc:showText(npc, ID.text.TIAN_TIAN_OFFSET)
        elseif not data.isReading and not instance:completed() then
            data.leader    = player:getID()
            data.isReading = true
            npc:clearPath()
            npc:showText(npc, ID.text.TIAN_TIAN_OFFSET + 1)
            npc:showText(npc, ID.text.TIAN_TIAN_OFFSET + 2)
            npc:timer(4000, function(npcArg)
                data.isReading = false
                read(instance, npcArg)
            end)
        end
    end
end

return content
