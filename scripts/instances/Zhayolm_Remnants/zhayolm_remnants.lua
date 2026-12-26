-----------------------------------
-- Salvage : Zhayolm Remnants
-----------------------------------
local ID = zones[xi.zone.ZHAYOLM_REMNANTS]
-----------------------------------
local content = InstanceSalvage:new()

local secondFloorDoors = { ID.npc.DOOR_2_1, ID.npc.DOOR_2_2, ID.npc.DOOR_2_3, ID.npc.DOOR_2_4 }
local quadrants        = { 'north_east', 'south_east', 'south_west', 'north_west' }

-- stage, progress   The floor and the path. Mobs and doors ask for them.
-- doors             Those that can be opened from the start.
-- exits             The events of the transporters.
content.steps =
{
    {
        name     = 'first',
        stage    = 1,
        progress = 1,
        groups   = { 'puks', 'zizs', 'lindwurms', 'bugards', 'first_floor_zenists' },
        doors    = ID.npc.DOOR_1_0,
        exits    = { [200] = 'north_east', [201] = 'south_east', [202] = 'south_west', [203] = 'north_west' },
    },
    { name = 'north_east', stage = 2, progress = 1, exits = { [204] = 'third' } },
    { name = 'south_east', stage = 2, progress = 2, exits = { [204] = 'third' } },
    { name = 'south_west', stage = 2, progress = 3, exits = { [204] = 'third' } },
    { name = 'north_west', stage = 2, progress = 4, exits = { [204] = 'third' } },
    {
        name     = 'third',
        stage    = 3,
        progress = 0,
        groups   = { 'third_floor_south', 'third_floor_north' },
        doors    = { ID.npc.DOOR_3_1, ID.npc.DOOR_3_2 },
        exits    = { [205] = 'fourth_south', [206] = { 'fourth_north_1', 'fourth_north_2' } },
    },
    {
        name     = 'fourth_south',
        stage    = 4,
        progress = 1,
        groups   = { 'fourth_floor_south' },
        doors    = ID.npc.DOOR_4_1,
        exits    = { [207] = 'fifth_south', [208] = 'fifth_north' },
    },
    {
        name     = 'fourth_north_1',
        stage    = 4,
        progress = 2,
        groups   = { 'fourth_floor_north_1' },
        doors    = ID.npc.DOOR_4_2,
        exits    = { [206] = 'fourth_north_2', [207] = 'fifth_south', [208] = 'fifth_north' },
    },
    {
        name     = 'fourth_north_2',
        stage    = 4,
        progress = 3,
        groups   = { 'fourth_floor_north_2' },
        doors    = ID.npc.DOOR_4_2,
        exits    = { [206] = 'fourth_north_1', [207] = 'fifth_south', [208] = 'fifth_north' },
    },
    { name = 'fifth_south', stage = 5, progress = 2, groups = { 'fifth_floor_south' }, doors = ID.npc.DOOR_5_2, exits = { [209] = 'sixth' } },
    { name = 'fifth_north', stage = 5, progress = 1, groups = { 'fifth_floor_north' }, doors = ID.npc.DOOR_5_1, exits = { [209] = 'sixth' } },
    { name = 'sixth',       stage = 6, progress = 1, groups = { 'sixth_floor' },       exits = { [210] = 'seventh' } },
    { name = 'seventh',     stage = 7, progress = 1, groups = { 'seventh_floor' },     doors = ID.npc.DOOR_7_1, exits = {} },
}

-- Who comes for a group that fell.
local avengers =
{
    puks      = ID.mob.POROGGO_GENT[1],
    zizs      = ID.mob.POROGGO_GENT[2],
    lindwurms = ID.mob.POROGGO_GENT[3],
    bugards   = ID.mob.POROGGO_GENT[4],
}

-- What the boss of each path on the second floor gives access to.
local secondFloorNpcs =
{
    { ID.npc.SLOT },
    { ID.npc.SLOT, ID.npc.SOCKET },
    { ID.npc.SLOT, ID.npc.SOCKET },
    { ID.npc.SOCKET },
}

local function spawnOnce(instance, mobId)
    local mob = GetMobByID(mobId, instance)
    if mob and mob:getLocalVar('spawned') == 0 then
        mob:setLocalVar('spawned', 1)
        SpawnMob(mobId, instance)

        return mob
    end
end

local function countWithoutPathos(instance)
    local count = 0
    for _, player in pairs(instance:getChars()) do
        if
            not player:hasStatusEffect(xi.effect.ENCUMBRANCE_I) and
            not player:hasStatusEffect(xi.effect.OBLIVISCENCE) and
            not player:hasStatusEffect(xi.effect.OMERTA) and
            not player:hasStatusEffect(xi.effect.IMPAIRMENT) and
            not player:hasStatusEffect(xi.effect.DEBILITATION)
        then
            count = count + 1
        end
    end

    return count
end

function content:onCreated(instance, leader)
    instance:setLocalVar('dayElement', VanadielDayOfTheWeek() + 1) -- have to +1 due to firesday (0)
    instance:setLocalVar('timeEntered', GetSystemTime())
end

function content:onFirstEnter(player, instance)
    xi.salvage.instanceRegister(player, xi.item.CAGE_OF_Z_REMNANTS_FIREFLIES)
end

function content:onStep(instance, step)
    if step.doors then
        xi.salvage.unsealDoors(instance, step.doors)
    end

    local elapsed = GetSystemTime() - instance:getLocalVar('timeEntered')

    if step.name == 'north_east' then
        GetNPCByID(ID.npc.SOCKET, instance):setStatus(xi.status.NORMAL)
    elseif step.name == 'north_west' then
        GetNPCByID(ID.npc.SLOT, instance):setStatus(xi.status.NORMAL)
    elseif step.name == 'fourth_south' and elapsed <= 47 * 60 then
        spawnOnce(instance, ID.mob.POROGGO_MADAME[4])
    elseif step.stage == 4 and step.progress > 1 and elapsed <= 30 * 60 then
        spawnOnce(instance, ID.mob.POROGGO_MADAME[5])
    elseif step.name == 'sixth' and instance:getLocalVar('killedNMs') >= 4 then
        SpawnMob(ID.mob.POROGGO_MADAME[8], instance)
    elseif step.name == 'seventh' then
        instance:setLocalVar('exitPoint', math.randomInt(12, 13))
    end
end

-- The boss of the path the party took opens the other three.
local function openSecondFloor(instance, path)
    instance:setLocalVar('stageComplete', 2)

    for _, npcId in ipairs(secondFloorNpcs[path]) do
        GetNPCByID(npcId, instance):setStatus(xi.status.NORMAL)
    end

    for index, quadrant in ipairs(quadrants) do
        if index ~= path then
            instance:spawnGroup(quadrant)
        end
    end

    xi.salvage.unsealDoors(instance, secondFloorDoors)
    for index, door in ipairs(secondFloorDoors) do
        xi.salvage.onDoorOpen(GetNPCByID(door, instance), nil, index == 1 and 5 or nil)
    end
end

function content:onGroupDefeated(instance, group)
    local path = instance:getProgress()

    if avengers[group] then
        SpawnMob(avengers[group], instance)
        return
    end

    for index, quadrant in ipairs(quadrants) do
        if group == quadrant and not instance:getData()[quadrant] then
            instance:getData()[quadrant] = true
            instance:spawnGroup(string.format('%s_boss', quadrant))
        elseif group == string.format('%s_boss', quadrant) and path == index then
            openSecondFloor(instance, index)
        end
    end

    if group == 'third_floor_south' then
        local madame = spawnOnce(instance, ID.mob.POROGGO_MADAME[3])
        if madame then
            madame:setPos(380, -4, 389)
            xi.salvage.addBossLoot(madame, xi.salvage.bossLoot.CELLS)
        end
    elseif group == 'third_floor_north' then
        local madame = spawnOnce(instance, ID.mob.POROGGO_MADAME[3])
        if madame then
            madame:setPos(300, -4, 526)
            xi.salvage.addBossLoot(madame, xi.salvage.bossLoot.ARMOR)
            madame:setMaxHP(10150)
            madame:updateHealth()
        end
    end
end

function content:onTick(instance, elapsed)
    if instance:getStage() ~= 5 or instance:getLocalVar('spawned5th') == 1 then
        return
    end

    local isNorth = instance:getProgress() == 1
    if countWithoutPathos(instance) >= (isNorth and 3 or 1) then
        instance:setLocalVar('spawned5th', 1)
        SpawnMob(ID.mob.POROGGO_MADAME[isNorth and 7 or 6], instance)
    end
end

function content:onTriggerAreaEnter(player, triggerArea)
    local instance = player:getInstance()
    local areaID   = triggerArea:getTriggerAreaID()

    if instance:getLocalVar('stageComplete') == instance:getStage() then
        if areaID <= 11 then
            player:startOptionalCutscene(199 + areaID, { cs_option = 1 })
        elseif
            instance:getLocalVar('exitPoint') == areaID and
            player:getLocalVar('responded') == 0
        then
            player:startOptionalCutscene(211, { cs_option = 1 })
            player:setLocalVar('responded', 1)
        end
    -- Floor 4 return code
    elseif areaID == 9 and instance:getLocalVar('notComplete') == 1 then
        player:startOptionalCutscene(206, { cs_option = 1 })
    elseif player:getLocalVar('responded') == 0 then
        player:messageSpecial(ID.text.NOT_RESPONDING)
        player:setLocalVar('responded', 1)
    end
end

function content:onTriggerAreaLeave(player, triggerArea)
    if player:getLocalVar('responded') == 1 then
        player:setLocalVar('responded', 0)
    end
end

function content:onEventUpdate(player, csid, option, npc)
    local instance = player:getInstance()
    if
        option ~= 1 or
        csid < 200 or
        csid > 210 or
        instance:getLocalVar('transportUser') ~= 0
    then
        return
    end

    if instance:getLocalVar('stageComplete') == instance:getStage() then
        xi.salvage.onTransportUpdate(player, instance)
    -- 4th Floor return mechanics
    elseif csid == 206 and instance:getLocalVar('notComplete') == 1 then
        xi.salvage.onTransportUpdate(player, instance)
        GetNPCByID(ID.npc.DOOR_4_2, instance):setAnimation(xi.animation.CLOSE_DOOR)
        GetNPCByID(ID.npc.DOOR_4_2, instance):setUntargetable(false)
        instance:setLocalVar('notComplete', 0)
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()

    if csid == 101 then
        xi.salvage.introduce(player)
    elseif csid == 211 and option == 1 then
        instance:complete()
    elseif option == 1 and instance:getLocalVar('transportUser') == player:getID() then
        if self:takeExit(instance, csid) then
            xi.salvage.teleportGroup(player)
        end
    end
end

return content
