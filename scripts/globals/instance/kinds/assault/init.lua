-----------------------------------
-- Instance class: Assault
-- Orders, points and rewards are in the assault block of instances.yaml.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

xi.assault = xi.assault or {}
-----------------------------------

---@class TInstanceAssault : TInstance
InstanceAssault = InstanceAssault or Instance:extend()

InstanceAssault.needsBlock = 'assault'

function InstanceAssault:canJoin(player)
    local mission = self.assault.mission
    local area    = xi.assault.missionToArea[mission]

    return player:getCurrentAssault() == mission and
        player:hasKeyItem(xi.assault.areaData[area].orders) and
        player:getCharVar('assaultEntered') == 0 and
        player:getCharVar('AssaultFailed') == 0 and
        player:getMainLvl() >= 50
end

function InstanceAssault:canRegister(player)
    return player:hasKeyItem(xi.keyItem.ASSAULT_ARMBAND), xi.keyItem.ASSAULT_ARMBAND
end

function InstanceAssault:prepare(player, entry)
    local text = zones[player:getZoneID()].text

    if
        player:getGMLevel() == 0 and
        player:getPartySize() < xi.settings.main.ASSAULT_MINIMUM
    then
        player:messageSpecial(text.MEMBER_TOO_FAR - 1, xi.settings.main.ASSAULT_MINIMUM)
        return false
    end

    if player:checkSoloPartyAlliance() == 2 then
        player:messageText(player, text.MEMBER_NO_REQS + 1, false)
        return false
    end

    -- The two low bits are the level cap.
    entry.settings.levelCap = xi.assault.levelCapByIndex[bit.band(entry.option, 0x03)]

    return true
end

function InstanceAssault:onCreated(instance, leader)
    local ID      = zones[instance:getZone():getID()]
    local assault = self.assault

    -- Lowers every mob that spawns from here on. Nobody picked one when a GM started it.
    instance:setLevelCap(instance:getSettings().levelCap or 0)
    leader:setCharVar('Assault_Armband', 1)
    leader:delKeyItem(xi.keyItem.ASSAULT_ARMBAND)

    local rune = assault.runeOfRelease
    if rune then
        GetNPCByID(ID.npc.RUNE_OF_RELEASE, instance):setPos(rune.x, rune.y, rune.z, rune.rot)
    end

    local lockbox = assault.ancientLockbox
    if lockbox then
        GetNPCByID(ID.npc.ANCIENT_LOCKBOX, instance):setPos(lockbox.x, lockbox.y, lockbox.z, lockbox.rot)
    end
end

function InstanceAssault:onTrigger(player, npc)
    if npc:getName() == 'Ancient_Lockbox' then
        xi.assault.onLockboxTrigger(player, npc)
    elseif
        npc:getName() == 'Rune_of_Release' and
        npc:getInstance():completed()
    then
        player:startEvent(100, xi.assault.missionToArea[self.assault.mission])
    end
end

function InstanceAssault:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    if
        csid == 100 and
        option == 1 and
        instance:completed()
    then
        self:pay(instance)
    end
end

function InstanceAssault:onFirstEnter(player, instance)
    local text    = zones[player:getZoneID()].text
    local mission = self.assault.mission

    player:setCharVar('assaultEntered', mission)

    -- Entering pays 100 points without a message.
    player:addAssaultPoint(xi.assault.missionToArea[mission], 100)

    player:messageSpecial(text.ASSAULT_START_OFFSET + mission, mission)
    player:messageSpecial(text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
end

-- Players leave through the Rune of Release.
function InstanceAssault:onComplete(instance)
    local ID   = zones[instance:getZone():getID()]
    local grid = self.assault.releaseGrid

    GetNPCByID(ID.npc.RUNE_OF_RELEASE, instance):setStatus(xi.status.NORMAL)
    GetNPCByID(ID.npc.ANCIENT_LOCKBOX, instance):setStatus(xi.status.NORMAL)

    for _, player in pairs(instance:getChars()) do
        if grid then
            player:messageSpecial(ID.text.RUNE_UNLOCKED_POS, grid.x, grid.z)
        else
            player:messageSpecial(ID.text.RUNE_UNLOCKED)
        end
    end
end

function InstanceAssault:onFail(instance)
    for _, mob in pairs(instance:getMobs()) do
        DespawnMob(mob:getID(), instance)
    end

    for _, player in pairs(instance:getChars()) do
        player:setCharVar('assaultEntered', 0)
        player:setCharVar('AssaultFailed', 1)
    end
end

-----------------------------------
-- For scripts
-----------------------------------

-- What the run is worth to each of up to three players. For those where it depends on how it went.
function InstanceAssault:getPoints(instance)
    return self.assault.points
end

-- Returns false when they have one.
function InstanceAssault:giveTempItem(player, itemId)
    if not player:addTempItem(itemId) then
        return false
    end

    player:messageSpecial(zones[player:getZoneID()].text.TEMP_ITEM, itemId)

    return true
end

-----------------------------------
-- The Rune of Release pays everyone and lets them out.
-----------------------------------
function InstanceAssault:pay(instance)
    local mission    = self.assault.mission
    local area       = xi.assault.missionToArea[mission]
    local text       = zones[instance:getZone():getID()].text
    local members    = instance:getChars()
    local basePoints = self:getPoints(instance) * (1 - math.max((#members - 3) * 0.1, 0))

    for _, member in pairs(members) do
        if member:getLocalVar('AssaultPointsAwarded') == 0 then
            member:setLocalVar('AssaultPointsAwarded', 1)

            local points    = basePoints
            local promotion = 1

            -- Leader
            if member:getCharVar('Assault_Armband') == 1 then
                points = points * 1.1
            end

            -- First win
            if not member:hasCompletedAssault(mission) then
                points    = points * 1.5
                promotion = 5
            end

            points = math.floor(points)

            -- 100 of these were paid at the entrance.
            member:addAssaultPoint(area, math.max(points - 100, 0))
            member:messageSpecial(text.ASSAULT_POINTS_OBTAINED, points)

            member:setCharVar('AssaultPromotion', member:getCharVar('AssaultPromotion') + promotion)
            member:setCharVar('AssaultComplete', 1)
            member:setCharVar('assaultEntered', 0)
            member:setCharVar('Assault_Armband', 0)
        end
    end

    for _, mob in pairs(instance:getMobs()) do
        DespawnMob(mob:getID(), instance)
    end

    instance:release()
end
