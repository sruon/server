-----------------------------------
-- Assault: Imperial Treasure Retrieval
-- !instance 66 imperial_treasure_retrieval
-- Objective: Recover the treasure
-- https://ffxiclopedia.fandom.com/wiki/Imperial_Treasure_Retrieval
--
-- Nine coffers hold a gem each. Players bring them to Zahakahm, and the Mamool Ja bring them to their own camp.
-- One who catches a player with a gem takes it, and one who is caught with a gem loses it. Zahakahm ends it once there is one.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

local events = { caught = 133, delivers = 134, givesUp = 135 }

local gems =
{
    xi.item.RUBY,
    xi.item.DIAMOND,
    xi.item.SPINEL,
    xi.item.TOPAZ,
    xi.item.GARNET,
    xi.item.PERIDOT,
    xi.item.ONYX,
    xi.item.SAPPHIRE,
    xi.item.EMERALD,
}

local badges =
{
    'Red_Badge_Mamool_Ja',
    'Blue_Badge_Mamool_Ja',
    'Yellow_Badge_Mamool_Ja',
    'Green_Badge_Mamool_Ja',
    'White_Badge_Mamool_Ja',
    'Black_Badge_Mamool_Ja',
}

local seesFrom  = 10 -- Capture needed
local catchesAt = 3
local guards    = { 'Green_Badge_Mamool_Ja', 'White_Badge_Mamool_Ja', 'Black_Badge_Mamool_Ja' }
local setsOutAt = 90 -- The first coffer they opened was at 134 seconds.

local function getGem(player)
    for _, gem in ipairs(gems) do
        if player:hasItem(gem, xi.inv.TEMP_ITEMS) then
            return gem
        end
    end
end

local function tellAll(instance, message, gem)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(message, gem)
    end
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.ours   = 0
    data.gemsIn = {}
    data.heldBy = {}

    for index, coffer in ipairs(self:findAll(instance, 'Coffer')) do
        data.gemsIn[coffer:getID()] = gems[index]
    end

    for _, name in ipairs(badges) do
        self:findAll(instance, name)[1]:initNpcAi()
    end
end

-- The next coffer for one of them. Only half of them go for the coffers, the others watch the way.
local function findCoffer(instance, badge)
    local data = instance:getData()
    local nearest
    for cofferId in pairs(data.gemsIn) do
        local coffer = GetNPCByID(cofferId, instance)
        if
            not nearest or
            badge:checkDistance(coffer) < badge:checkDistance(nearest)
        then
            nearest = coffer
        end
    end

    return nearest
end

local function walkTo(npc, at)
    if not npc:isFollowingPath() then
        npc:pathTo(at.x, at.y, at.z, xi.path.flag.SCRIPT)
    end
end

local function catchPlayers(instance, badge)
    for _, player in pairs(instance:getChars()) do
        local gem      = getGem(player)
        local distance = badge:checkDistance(player)
        if
            gem and
            player:getLocalVar('isCaught') == 0 and
            distance < seesFrom and
            badge:canSee(player)
        then
            if distance > catchesAt then
                badge:pathTo(player:getXPos(), player:getYPos(), player:getZPos(), xi.path.flag.SCRIPT)
                return true
            end

            player:setLocalVar('isCaught', 1)
            player:delItem(gem, 1, xi.inv.TEMP_ITEMS)
            instance:getData().heldBy[badge:getID()] = gem
            tellAll(instance, ID.text.GEM_OFFSET + 6, gem)
            player:startEvent(events.caught)
            badge:clearPath()

            return true
        end
    end

    return false
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    for _, name in ipairs(badges) do
        local badge   = self:findAll(instance, name)[1]
        local badgeId = badge:getID()
        local gem     = data.heldBy[badgeId]
        local camp    = instance:getWarp('their_camp')

        if gem then
            walkTo(badge, camp)

            if badge:checkDistance(camp) < 5 then
                data.heldBy[badgeId] = nil
                tellAll(instance, ID.text.GEM_OFFSET + 7, gem)
            end
        elseif
            not catchPlayers(instance, badge) and
            elapsed >= setsOutAt and
            not utils.contains(name, guards)
        then
            local coffer = findCoffer(instance, badge)
            if coffer then
                walkTo(badge, coffer:getPos())

                if badge:checkDistance(coffer) < 3 then
                    gem = data.gemsIn[coffer:getID()]
                    data.gemsIn[coffer:getID()] = nil
                    data.heldBy[badgeId]        = gem
                    coffer:entityAnimationPacket(xi.animationString.OPEN_CRATE_GLOW)
                    tellAll(instance, ID.text.GEM_OFFSET + 5, gem)
                end
            end
        end
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()
    local name     = npc:getName()

    if name == 'Coffer' then
        local gem = data.gemsIn[npc:getID()]
        if not gem then
            return
        end

        if getGem(player) then
            player:messageSpecial(ID.text.GEM_OFFSET)
        elseif self:giveTempItem(player, gem) then
            data.gemsIn[npc:getID()] = nil
            npc:entityAnimationPacket(xi.animationString.OPEN_CRATE_GLOW)
            tellAll(instance, ID.text.GEM_OFFSET + 2, gem)
        end
    elseif utils.contains(name, badges) then
        local gem = data.heldBy[npc:getID()]
        if not gem then
            npc:showText(npc, ID.text.BADGE_OFFSET + 2)
        elseif not getGem(player) and player:addTempItem(gem) then
            data.heldBy[npc:getID()] = nil
            npc:clearPath()
            npc:showText(npc, ID.text.BADGE_OFFSET + 1)
            player:messageSpecial(ID.text.FOUND_TEMP_ITEM, gem)
            tellAll(instance, ID.text.GEM_OFFSET + 3, gem)
        end
    elseif name == 'Zahakahm' then
        if instance:completed() then
            npc:showText(npc, ID.text.ZAHAKAHM_OFFSET + 5)
        elseif getGem(player) then
            player:startEvent(events.delivers)
        elseif data.ours > 0 then
            player:startEvent(events.givesUp)
        else
            for line = 0, 2 do
                npc:showText(npc, ID.text.ZAHAKAHM_OFFSET + line)
            end
        end
    end
end

function content:onEventUpdate(player, csid, option, npc)
    if csid == events.caught then
        return self:warpTo(player, 'caught')
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    local data     = instance:getData()

    if csid == events.caught then
        player:setLocalVar('isCaught', 0)
        player:messageSpecial(ID.text.CARRIER_OFFSET)
        player:messageSpecial(ID.text.CARRIER_OFFSET + 1)
    elseif csid == events.delivers and not instance:completed() then
        local gem = getGem(player)
        if gem then
            player:delItem(gem, 1, xi.inv.TEMP_ITEMS)
            data.ours = data.ours + 1
            npc:showText(npc, ID.text.ZAHAKAHM_OFFSET + 3)
            tellAll(instance, ID.text.GEM_OFFSET + 4, gem)
        end
    elseif csid == events.givesUp and option == 1 and data.ours > 0 then
        npc:showText(npc, ID.text.ZAHAKAHM_OFFSET + 4, data.ours)
        instance:complete()
    end
end

-- 332 for one in the capture. Capture needed for more.
function content:getPoints(instance)
    return math.floor((500 + 500 * instance:getData().ours) / 3)
end

return content
