-----------------------------------
-- Assault: Operation: Black Pearl
-- !instance 63 operation_black_pearl
-- Objective: Rescue Princess Kadjaya
-- https://wiki.ffo.jp/html/8583.html
--
-- It begins when someone talks to Whyjham. Two waves of beasts come through the tunnels, each with a troll behind them.
-- When a troll falls, the next wave comes. After the third troll it is Jorporbor, and he is the win.
-- A single hit on Kadjaya loses it. Each guard who falls costs points.
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------
local content = InstanceAssault:new()

local guards      = { 'Kudjreel', 'Yanshaal', 'Djahama' }
local seesFrom    = 12
local warnsFrom   = 45
local trollsUntil = 3
local lastWave    = 4

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.trolls = 0
    data.wave   = 0
    data.mobs   = {}
end

local function sendWave(instance)
    local data = instance:getData()
    if data.wave == lastWave then
        return
    end

    data.wave = data.wave + 1
    for _, mobId in ipairs(instance:spawnGroup(fmt('wave_{}', data.wave))) do
        table.insert(data.mobs, mobId)
    end

    data.hasWarned = {}
end

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Kadjaya' then
        mob:setAutoAttackEnabled(false)
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:addListener('TAKE_DAMAGE', 'PEARL_HIT', function(mobArg)
            if not instance:completed() and not instance:failed() then
                mobArg:showText(mobArg, ID.text.KADJAYA_ATTACKED)
                instance:fail()
            end
        end)
    elseif utils.contains(mob:getName(), guards) then
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setHP(1)
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()

    if npc:getName() == 'Kadjaya' then
        npc:showText(npc, ID.text.KADJAYA_OFFSET + (instance:completed() and 1 or 0))
    elseif npc:getName() == 'Whyjham' then
        if instance:completed() then
            npc:showText(npc, ID.text.KADJAYA_OFFSET + 2)
        elseif data.wave > 0 then
            npc:showText(npc, ID.text.WHYJHAM_OFFSET + 1)
        else
            npc:showText(npc, ID.text.WHYJHAM_OFFSET)
            sendWave(instance)
            sendWave(instance)
        end
    end
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    if data.wave == 0 then
        return
    end

    local kadjaya = self:findAll(instance, 'Kadjaya')[1]
    self:march(instance, data.mobs, kadjaya:getPos(), seesFrom)

    for _, name in ipairs(guards) do
        local guard = self:findAll(instance, name)[1]
        if guard:isAlive() and not data.hasWarned[name] then
            for _, mobId in ipairs(data.mobs) do
                local mob = GetMobByID(mobId, instance)
                if mob and mob:isAlive() and mob:checkDistance(guard) < warnsFrom then
                    data.hasWarned[name] = true
                    guard:showText(guard, ID.text.GUARD_WARNS + math.randomInt(0, 2))
                    break
                end
            end
        end
    end
end

function content:onMobDefeated(instance, mob)
    local data = instance:getData()
    local name = mob:getName()

    if utils.contains(name, guards) then
        mob:showText(mob, ID.text.GUARD_FALLS + math.randomInt(0, 2))
    elseif name == 'Jorporbor_the_Hellraker' then
        for _, mobId in ipairs(data.mobs) do
            DespawnMob(mobId, instance)
        end

        instance:complete()
    elseif name == 'Troll_Combatant' then
        data.trolls = data.trolls + 1
        sendWave(instance)

        if data.trolls == trollsUntil then
            table.insert(data.mobs, instance:spawnGroup('jorporbor')[1])
        end
    end
end

function content:getPoints(instance)
    local fallen = 0
    for _, name in ipairs(guards) do
        if not self:findAll(instance, name)[1]:isAlive() then
            fallen = fallen + 1
        end
    end

    return math.floor((4200 - 400 * fallen) / 3)
end

return content
