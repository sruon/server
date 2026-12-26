-----------------------------------
-- Instance class: battles of the missions and quests of Wings of the Goddess
--
-- The leader needs the key item, the others need it or have been through this before. It is gone once they are in.
-- https://ffxiclopedia.fandom.com/wiki/Blood_of_Heroes
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

---@class TInstanceCrystalWar : TInstance
---@field mission integer?         The mission it is for, or else
---@field quest integer?           the quest.
---@field var string?              The variable of the mission or quest that says how far a player is. Missions without one use their status.
---@field before integer?          What it is for those who still have to win.
---@field after integer?           What it is once they did.
---@field lost integer?            What it is after a loss, for those who still have to win.
---@field isKeyTomorrow boolean?   After a loss, there is a new key item the next game day.
---@field mustLive string[]?       It is lost when one of these falls.
---@field alliesWait integer?      Seconds until those who help go ahead by themselves.
InstanceCrystalWar = InstanceCrystalWar or Instance:extend()

local wotg       = xi.mission.log_id.WOTG
local crystalWar = xi.questLog.CRYSTAL_WAR

local function hasToWin(player, content)
    if content.quest then
        return player:getQuestStatus(crystalWar, content.quest) == xi.questStatus.QUEST_ACCEPTED and
            xi.quest.getVar(player, crystalWar, content.quest, content.var) == content.before
    end

    if player:getCurrentMission(wotg) ~= content.mission then
        return false
    end

    if content.var then
        return xi.mission.getVar(player, wotg, content.mission, content.var) == content.before
    end

    return player:getMissionStatus(wotg) == content.before
end

local function setVar(player, content, name, value)
    if content.quest then
        xi.quest.setVar(player, crystalWar, content.quest, name, value)
    elseif name then
        xi.mission.setVar(player, wotg, content.mission, name, value)
    else
        player:setMissionStatus(wotg, value)
    end
end

function InstanceCrystalWar:canJoin(player)
    if self.needs and player:hasKeyItem(self.needs.keyItem) then
        return true
    end

    if self.quest then
        return player:hasCompletedQuest(crystalWar, self.quest)
    end

    return player:hasCompletedMission(wotg, self.mission)
end

-- Those whose quest is not scripted yet only need the key item.
function InstanceCrystalWar:canRegister(player)
    return not self.before or hasToWin(player, self)
end

function InstanceCrystalWar:onFirstEnter(player, instance)
    local text = zones[player:getZoneID()].text

    player:messageSpecial(text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)

    if player:hasKeyItem(self.needs.keyItem) then
        player:delKeyItem(self.needs.keyItem)
    end
end

function InstanceCrystalWar:onTick(instance, elapsed)
    if self.alliesWait then
        self:letAlliesFight(instance, elapsed, self.alliesWait)
    end
end

function InstanceCrystalWar:onMobDefeated(instance, mob)
    if self.mustLive and utils.contains(mob:getName(), self.mustLive) then
        instance:fail()
    end
end

function InstanceCrystalWar:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        if self.before and hasToWin(player, self) then
            setVar(player, self, self.var, self.after)
        end
    end
end

function InstanceCrystalWar:onFail(instance)
    for _, player in pairs(instance:getChars()) do
        if hasToWin(player, self) then
            if self.isKeyTomorrow then
                setVar(player, self, 'Timer', VanadielUniqueDay() + 1)
            end

            if self.lost then
                setVar(player, self, self.var, self.lost)
            end
        end
    end
end
