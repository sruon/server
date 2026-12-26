-----------------------------------
-- Steps of an instance: waves, floors, or anything else that comes one after the other.
--
-- The script of the instance lists them, in order:
--
-- content.steps =
-- {
--     { name = 'first' },
--     { name = 'second', warp = 'second', addedTime = utils.minutes(10), exits = { [1] = 'boss' } },
--     { name = 'boss' },
-- }
--
-- Each brings up mobs, and is done when those are down. Then the next one begins, and after the last one the run is won.
--
-- name         The group in the YAML that comes up. Also for exits and hooks.
-- groups       The groups that come up instead, when it is not the one with the step's name.
-- count        How many of the mobs have to fall. All of them when left out.
-- warp         The warp in the YAML that everyone is moved to.
-- opens        A door that opens, or a list of them. The YAML has it in doors.
-- keep         What the steps before brought up stays, and has to fall too.
-- timeLimit    Seconds until the next step begins, whatever is still up.
-- delay        Seconds between the end of the step before and this one.
-- addedTime    Seconds.
-- exits        The steps players can go to from here, by what they pick. A list means one of them at random.
--              With exits, even none, nothing begins until a script calls takeExit().
-- stage        For instance:getStage(). The step's place in the list when left out.
-- progress     For instance:getProgress().
--
-- A script can put more in a step for its own hooks. The server checks the names above when it starts.
-- When some of its own fields are warps as well, warpFields lists them, and they are checked too.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

local function toList(value)
    return type(value) == 'table' and value or { value }
end

-- The run gets its own copy, as pickSteps may change it.
local function copySteps(steps)
    local copies = {}
    for _, step in ipairs(steps or {}) do
        local copy = {}
        for key, value in pairs(step) do
            copy[key] = value
        end

        copy.groups = { unpack(step.groups or { step.name }) }
        table.insert(copies, copy)
    end

    return copies
end

-- Made once, the pick may be random.
local function getSteps(content, instance)
    local data = instance:getData()
    if not data.steps then
        data.steps = copySteps(content.steps)

        for _, level in ipairs(content:getLevels()) do
            local pickSteps = rawget(level, 'pickSteps')
            if pickSteps then
                data.steps = pickSteps(content, instance, data.steps)
            end
        end
    end

    return data.steps
end

-- A goal: this many of the mobs are down. All of them without a count.
function Instance:areDown(mobIds, count)
    return function(instance)
        local down = 0
        for _, mobId in ipairs(mobIds) do
            local mob = GetMobByID(mobId, instance)
            if not mob or not mob:isAlive() then
                down = down + 1
            end
        end

        return down >= (count or #mobIds)
    end
end

-- Changes what it takes to finish the step. The goal is a function that gets the instance, and is asked every second.
function Instance:setGoal(instance, goal)
    instance:getData().goal = goal
end

local function begin(content, instance, index)
    local step = getSteps(content, instance)[index]
    local data = instance:getData()

    if not step.keep then
        instance:despawnGroups()
        data.stepMobs = {}
    end

    instance:setLocalVar('step', index)
    instance:setStage(step.stage or index)

    if step.progress then
        instance:setProgress(step.progress)
    end

    if step.addedTime then
        instance:setTimeLeft(instance:getTimeLeft() + step.addedTime)

        for _, player in pairs(instance:getChars()) do
            player:countdown(instance:getTimeLeft())
        end
    end

    for _, door in ipairs(toList(step.opens or {})) do
        content:openDoor(instance, door)
    end

    for _, group in ipairs(step.groups) do
        for _, mobId in ipairs(instance:spawnGroup(group)) do
            table.insert(data.stepMobs, mobId)
        end
    end

    data.isStepDone = false
    data.stepBegan  = nil
    data.nextStep   = nil
    content:setGoal(instance, content:areDown(data.stepMobs, step.count))

    if step.warp then
        local at = instance:getWarp(step.warp)
        instance:setEntryPos(at)

        for _, player in pairs(instance:getChars()) do
            player:setPos(at)
        end
    end

    content:run('onStep', instance, step)
end

function Instance:getStep(instance)
    return getSteps(self, instance)[instance:getLocalVar('step')]
end

-- The ids of what the step brought up.
function Instance:getStepMobs(instance)
    return instance:getData().stepMobs
end

function Instance:isStepDone(instance)
    return instance:getData().isStepDone == true
end

-- Returns false when the step has no such exit.
function Instance:takeExit(instance, key)
    local exits = self:getStep(instance).exits or {}
    if not exits[key] then
        return false
    end

    local name = utils.randomEntry(toList(exits[key]))
    for index, other in ipairs(getSteps(self, instance)) do
        if other.name == name then
            begin(self, instance, index)
            return true
        end
    end

    return false
end

-- Takes down what is up, and no step begins on its own any more. The run itself goes on.
function Instance:stopSteps(instance)
    local data = instance:getData()
    data.isStepDone = true
    data.nextStep   = nil

    instance:despawnGroups()
end

-- The engine calls these two, the second one every second.
function Instance:startSteps(instance)
    if #getSteps(self, instance) > 0 then
        begin(self, instance, 1)
    end
end

function Instance:checkStep(instance, elapsed)
    local data = instance:getData()
    if data.nextStep then
        if elapsed >= data.nextStepAt then
            begin(self, instance, data.nextStep)
        end

        return
    end

    local step = self:getStep(instance)
    if
        not step or
        data.isStepDone or
        instance:completed() or
        instance:failed()
    then
        return
    end

    data.stepBegan = data.stepBegan or elapsed

    local isTimeUp = step.timeLimit and elapsed - data.stepBegan >= step.timeLimit
    if
        not isTimeUp and
        not data.goal(instance)
    then
        return
    end

    data.isStepDone = true

    self:run('onStepDone', instance, step)

    if step.exits then
        return
    end

    local index     = instance:getLocalVar('step') + 1
    local following = getSteps(self, instance)[index]
    if not following then
        instance:complete()
    elseif following.delay then
        data.nextStep   = index
        data.nextStepAt = elapsed + following.delay
    else
        begin(self, instance, index)
    end
end

-- Returns what is wrong with a script, or nil. The engine calls this when it starts.
function Instance:findMistake(groups, warps, doors)
    if self.needsBlock and not self[self.needsBlock] then
        return string.format('the instance has no \'%s\' in the YAML', self.needsBlock)
    end

    local steps = copySteps(self.steps)

    local names = {}
    for _, step in ipairs(steps) do
        if not step.name then
            return 'a step has no name'
        end

        if names[step.name] then
            return string.format('two steps are named \'%s\'', step.name)
        end

        names[step.name] = true
    end

    for _, step in ipairs(steps) do
        if #step.groups == 0 and not step.exits then
            return string.format('step \'%s\' has no mobs and no exits', step.name)
        end

        for _, group in ipairs(step.groups) do
            if not groups[group] then
                return string.format('step \'%s\' brings up \'%s\', which is no group', step.name, group)
            end
        end

        for _, door in ipairs(toList(step.opens or {})) do
            if not doors[door] then
                return string.format('step \'%s\' opens \'%s\', which is not in doors', step.name, door)
            end
        end

        for _, field in ipairs({ 'warp', unpack(self.warpFields or {}) }) do
            if step[field] and not warps[step[field]] then
                return string.format('step \'%s\' has the %s \'%s\', which is no warp', step.name, field, step[field])
            end
        end

        for _, exit in pairs(step.exits or {}) do
            for _, name in ipairs(toList(exit)) do
                if not names[name] then
                    return string.format('step \'%s\' has an exit to \'%s\', which is no step', step.name, name)
                end
            end
        end
    end

    return nil
end
