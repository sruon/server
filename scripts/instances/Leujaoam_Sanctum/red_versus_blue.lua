-----------------------------------
-- Assault: Red Versus Blue
-- !instance 69 red_versus_blue
-- Objective: Defeat Raubahn
-- https://wiki.ffo.jp/html/8563.html
--
-- The Red Scorpions hold their camp against the Immortals. Shailham begins it, and it is lost when he falls.
-- Each of his soldiers who falls costs points. Three Immortals come up behind him later.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

local captains = { 'Ganmuul', 'Jalyaat' }
local soldiers = { 'Dhiadjhar', 'Zhadjaraf', 'Rahdjab', 'Ghahnis', 'Tahbmar', 'Rhushouf' }
local seesFrom = 15

-- Seconds after the start. The captures have them at different times, so these are in the middle.
local setsOut = { vanguard = 10, raubahn = 60, ambush = 180 }

local red  = ID.text.RED_SCORPIONS_OFFSET
local blue = ID.text.IMMORTAL_SQUADS_OFFSET

function content:onTrigger(player, npc)
    if npc:getAllegiance() ~= xi.allegiance.PLAYER then
        return
    end

    if npc:getName() ~= 'Shailham' then
        npc:showText(npc, red + 1)
        return
    end

    local instance = npc:getInstance()
    local data     = instance:getData()
    if data.beganAt then
        return
    end

    data.beganAt = instance:getTimeLimit() - instance:getTimeLeft()
    data.squads  = {}
    npc:showText(npc, red)
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    if not data.beganAt then
        return
    end

    local shailham = self:findAll(instance, 'Shailham')[1]
    for squad, seconds in pairs(setsOut) do
        if elapsed - data.beganAt == seconds then
            data.squads[squad] = instance:spawnGroup(squad)

            if squad == 'ambush' then
                shailham:showText(shailham, red + 3)
            else
                local captain = self:findAll(instance, captains[squad == 'vanguard' and 1 or 2])[1]
                captain:showText(captain, squad == 'vanguard' and red + 6 or red + 5)
            end

            if squad == 'raubahn' then
                local raubahn = GetMobByID(ID.mob.RAUBAHN, instance)
                raubahn:setMobMod(xi.mobMod.NO_MOVE, 1)
                raubahn:showText(raubahn, blue)
            end
        end

        local marching = {}
        for _, mobId in ipairs(data.squads[squad] or {}) do
            if mobId ~= ID.mob.RAUBAHN then
                table.insert(marching, mobId)
            end
        end

        self:march(instance, marching, shailham:getPos(), seesFrom)
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getID() == ID.mob.RAUBAHN then
        instance:complete()
    elseif mob:getName() == 'Shailham' then
        instance:fail()
    end
end

function content:getPoints(instance)
    local fallen = 0
    for _, names in ipairs({ captains, soldiers }) do
        for _, name in ipairs(names) do
            if not self:findAll(instance, name)[1]:isAlive() then
                fallen = fallen + 1
            end
        end
    end

    return math.floor((5000 - 200 * fallen) / 3)
end

return content
