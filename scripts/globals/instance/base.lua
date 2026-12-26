-----------------------------------
-- Instances
--
-- An instance script (scripts/instances/<zone>/<name>.lua) says what happens in a run:
--
-- local content = InstanceAssault:new()
--
-- content.steps =
-- {
--     { name = 'trolls' },
-- }
--
-- return content
--
-- Instance:new() is for content that shares nothing with others. The classes of the systems are in scripts/globals/instance/kinds/.
-- data/zones/<zone>/instances.yaml has the setup: entrances, time limits, exits, and what it takes to go in.
--
-- self is the instance as the script and the YAML describe it. It is the same for every run.
-- instance is one run. What a run has to remember goes in instance:getData().
--
-- Hooks. Those that begin with "on" run for Instance, then for the class, then for the script. None of them calls the one before it.
--
-- onCreated(instance, leader)        The mobs and NPCs exist. Mobs spawn after this, unless they are scripted.
-- onFirstEnter(player, instance)     Once per player, shortly after they arrive.
-- onLeave(player, instance)          They leave through the exit. Not when they warp or log out.
-- onStep(instance, step)             A step began. setGoal() can change here what it takes.
-- onStepDone(instance, step)         A step is done.
-- onMobSpawn(instance, mob)          A mob came up, also when it comes back. For what the settings change about it.
-- onMobDefeated(instance, mob)       A mob fell, whoever brought it up. Also after the run is won.
-- onGroupDefeated(instance, group)   Every mob of a group that instance:spawnGroup() brought up is down.
-- onTick(instance, elapsed)          Every second until the run is won or lost.
-- onTimeWarning(instance, seconds)   At 600, 300, 60, 30 and 10 seconds left.
-- onWipe(instance)                   Everyone fell. The run is lost if nobody is back up within three minutes.
-- onProgress(instance, progress)     After instance:setProgress(). What it counts is up to the script.
-- onComplete(instance)               The run is won.
-- onFail(instance)                   The run is lost.
-- onTrigger(player, npc)             Someone used an NPC. Returning 0 keeps a door shut.
-- onEmote(player, emote, target)     Someone used an emote. The target can be nil.
-- onFishingCheck(player, areaId)     Someone cast a line. Returns what can bite, as ids of mobs or fish from the fishing tables.
-- onEventUpdate, onEventFinish, onTriggerAreaEnter and onTriggerAreaLeave are as in Zone.lua.
--
-- Questions. The class and the script both have to say yes.
--
-- canJoin(player)                    Whether this player may enter, besides having what the YAML needs. Asked for everyone in the party.
-- canRegister(player)                What the leader needs besides that. Can return the key item they lack as a second value.
-- prepare(player, entry)             Before a run is created. Adds to entry.settings, which are instance:getSettings() later.
--                                    Tells the player why not when it returns false.
--
-- Answers. The script's, or else the one of its class.
--
-- readOption(player, option)         The settings when this instance is the one picked in the menu, or else nil.
--                                    Only for entrances that do not send the slot.
-- readTrade(player, trade)           The settings when the items open this instance, or else nil. The YAML says that it is `traded`.
--                                    The parameters of the entrance event can come second. The items are taken when everyone can go.
-- eventParams(player)                Parameters of the entrance event.
--
-- pickSteps(instance, steps)         Returns the steps of this run. The script gets what the class returned.
--
-- For steps, see scripts/globals/instance/steps.lua.
--
-- A run is won when a script calls instance:complete() or its last step is done, and lost early when one calls instance:fail().
-----------------------------------

---@class TInstance
---@field parent TInstance?
---@field zone xi.zone
---@field name string
---@field slot integer
---@field clientId integer
---@field args integer[]
---@field needs { keyItem: xi.keyItem, consume: boolean, leaderOnly: boolean }?
---@field minLevel integer
---@field minPlayers integer
---@field alliance boolean
---@field traded boolean
---@field shared integer
---@field assault table?
---@field steps table[]?
---@field warpFields string[]?
Instance = Instance or {}

-- Set while the engine runs the hooks, so that a script can not run one a second time.
Instance.isRunning = false

local function isHook(key)
    return type(key) == 'string' and string.find(key, '^on%u') ~= nil
end

local function addField(class, key, value)
    if not isHook(key) then
        rawset(class, key, value)
        return
    end

    rawset(class, key, function(...)
        if not Instance.isRunning then
            error(string.format('%s runs by itself, a script does not call it', key), 2)
        end

        Instance.isRunning = false

        return value(...)
    end)
end

-- This file runs again when it is edited, and addField only sees what is not there yet.
for key in pairs(Instance) do
    if isHook(key) then
        Instance[key] = nil
    end
end

setmetatable(Instance, { __newindex = addField })

-- Makes a class out of this one.
---@return TInstance
function Instance:extend()
    local parent = self

    return setmetatable({ parent = parent },
    {
        __newindex = addField,

        __index = function(_, key)
            if not isHook(key) then
                return parent[key]
            end
        end,
    })
end

-- What a script returns.
---@return TInstance
function Instance:new()
    return self:extend()
end

-----------------------------------
-- Running the hooks
-----------------------------------

-- Instance first, the script last.
function Instance:getLevels()
    local levels = {}
    local level  = self
    while level do
        table.insert(levels, 1, level)
        level = rawget(level, 'parent')
    end

    return levels
end

-- Runs a hook of every level. Returns the last thing one of them returned.
function Instance:run(hook, ...)
    local result
    for _, level in ipairs(self:getLevels()) do
        local func = rawget(level, hook)
        if func then
            Instance.isRunning = true

            local returned = func(self, ...)
            if returned ~= nil then
                result = returned
            end
        end
    end

    Instance.isRunning = false

    return result
end

-- For events and trigger areas. Nil when no level has the hook, so that the zone gets them.
function Instance:getHandler(hook)
    for _, level in ipairs(self:getLevels()) do
        if rawget(level, hook) then
            return function(...)
                return self:run(hook, ...)
            end
        end
    end
end

-- Whether every level says yes, or does not care.
function Instance:allows(question, ...)
    for _, level in ipairs(self:getLevels()) do
        local func = rawget(level, question)
        if func then
            local allowed, missingKeyItem = func(self, ...)
            if not allowed then
                return false, missingKeyItem
            end
        end
    end

    return true
end

-- Whether this player may go in. With nothing to check, it is not open yet.
function Instance:admits(player, isLeader)
    if
        not self.needs and
        not self.canJoin and
        self.minLevel == 0
    then
        return false
    end

    if player:getMainLvl() < self.minLevel then
        return false
    end

    if
        self.needs and
        (isLeader or not self.needs.leaderOnly) and
        not player:hasKeyItem(self.needs.keyItem)
    then
        return false
    end

    return self:allows('canJoin', player)
end

-----------------------------------
-- What every run does
-- Not every zone has a line for the messages.
-----------------------------------

-- An overlay can have other messages than its zone, and then its class has them.
function Instance:getText(zoneId)
    return zones[zoneId].text
end

function Instance:onCreated(instance, leader)
    instance:setLocalVar('leader', leader:getID())
end

function Instance:onFirstEnter(player, instance)
    local needs = self.needs
    if
        not needs or
        not needs.consume or
        needs.leaderOnly and player:getID() ~= instance:getLocalVar('leader')
    then
        return
    end

    player:delKeyItem(needs.keyItem)

    local text = self:getText(player:getZoneID())
    if text.KEYITEM_LOST then
        player:messageSpecial(text.KEYITEM_LOST, needs.keyItem)
    end
end

function Instance:onTimeWarning(instance, seconds)
    local text = self:getText(instance:getZone():getID())
    if not text.TIME_REMAINING_MINUTES then
        return
    end

    for _, player in pairs(instance:getChars()) do
        if seconds >= 60 then
            player:messageSpecial(text.TIME_REMAINING_MINUTES, seconds / 60)
        else
            player:messageSpecial(text.TIME_REMAINING_SECONDS, seconds)
        end
    end
end

function Instance:onWipe(instance)
    local text = self:getText(instance:getZone():getID())
    if not text.PARTY_FALLEN then
        return
    end

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(text.PARTY_FALLEN, 3)
    end
end

function Instance:onFail(instance)
    local text = self:getText(instance:getZone():getID())
    if not text.MISSION_FAILED then
        return
    end

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(text.MISSION_FAILED, 10, 10)
    end
end

-----------------------------------
-- For scripts
-----------------------------------

-- Whether a mob with one of these names is still up. The names are the ones in mobs.yaml.
function Instance:isAnyAlive(instance, mobNames)
    for _, mob in pairs(instance:getMobs()) do
        if mob:isAlive() and utils.contains(mob:getName(), mobNames) then
            return true
        end
    end

    return false
end

-- The mobs and NPCs with this name, in the order of their ids.
function Instance:findAll(instance, name)
    local found = {}
    for _, entities in ipairs({ instance:getMobs(), instance:getNpcs() }) do
        for _, entity in pairs(entities) do
            if entity:getName() == name then
                table.insert(found, entity)
            end
        end
    end

    table.sort(found, function(first, second)
        return first:getID() < second:getID()
    end)

    return found
end

-- Puts everyone with this name at a different one of the places in the YAML. Those left over are taken away.
function Instance:scatter(instance, name, placesName)
    local places = utils.shuffle(instance:getPlaces(placesName))
    for index, entity in ipairs(self:findAll(instance, name)) do
        if places[index] then
            entity:setPos(places[index])
        else
            entity:setStatus(xi.status.DISAPPEAR)
        end
    end
end

-- Someone who goes after a player until they are this close. For onTick(). An NPC needs initNpcAi() first.
function Instance:walkAfter(walker, player, distance)
    if walker:checkDistance(player) > distance then
        walker:pathTo(player:getXPos(), player:getYPos(), player:getZPos(), xi.path.flag.SCRIPT)
    end
end

-- Who of the players and those who help them is nearest to a mob, and how far away. Nil when nobody is.
function Instance:findNearestFoe(instance, mob)
    local nearest
    local distance = math.huge
    for _, entities in ipairs({ instance:getChars(), instance:getMobs() }) do
        for _, entity in pairs(entities) do
            if
                entity:isAlive() and
                entity:getAllegiance() == xi.allegiance.PLAYER and
                mob:checkDistance(entity) < distance
            then
                nearest  = entity
                distance = mob:checkDistance(entity)
            end
        end
    end

    return nearest, distance
end

-- Enemies that march to a place, and fight whoever they meet. For onTick().
function Instance:march(instance, mobIds, at, seesFrom)
    for _, mobId in ipairs(mobIds) do
        local mob = GetMobByID(mobId, instance)
        if
            mob and
            mob:isAlive() and
            not mob:isEngaged()
        then
            local foe, distance = self:findNearestFoe(instance, mob)
            if foe and distance < seesFrom then
                mob:updateEnmity(foe)
            elseif not mob:isFollowingPath() then
                mob:pathTo(at.x, at.y, at.z, bit.bor(xi.path.flag.RUN, xi.path.flag.SCRIPT))
            end
        end
    end
end

-- Those who help the players fight from when a player draws, or after this many seconds. For onTick().
-- When that was is in instance:getData().beganAt.
function Instance:letAlliesFight(instance, elapsed, seconds)
    local data = instance:getData()
    if not data.beganAt then
        local hasBegun = seconds and elapsed >= seconds
        for _, player in pairs(instance:getChars()) do
            hasBegun = hasBegun or player:isEngaged()
        end

        if not hasBegun then
            return
        end

        data.beganAt = elapsed
    end

    for _, mob in pairs(instance:getMobs()) do
        if mob:isAlly() and mob:isAlive() then
            xi.ally.startAssist(mob, xi.ally.ASSIST_PLAYER)
        end
    end
end

function Instance:openDoor(instance, name)
    for _, npc in pairs(instance:getNpcs()) do
        if npc:getName() == name then
            npc:setAnimation(xi.animation.OPEN_DOOR)
        end
    end
end

-- For the update of an event in which the client moves on its own, and tells us where it went.
-- The hook has to return this, or the client gets to pick where it is.
function Instance:warpTo(player, name)
    player:setPos(player:getInstance():getWarp(name))

    return 0
end
