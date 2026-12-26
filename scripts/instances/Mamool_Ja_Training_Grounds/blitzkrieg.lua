-----------------------------------
-- Assault: Blitzkrieg
-- !instance 66 blitzkrieg
-- Objective: Annihilate the enemy
-- https://ffxiclopedia.fandom.com/wiki/Blitzkrieg
--
-- After a minute, freshly molted Mamool Ja and their pets pour in until 200 are down. That is the win.
-- When enough of the first hundred were Mamool Ja, Bluethunder Kaqool Ja shows up with the key to a prisoner.
-- Letting her out brings a hundred more, and a wyvern. Those pay extra, and so does she when she lives.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

local beginsAt        = 60
local firstWave       = 200
local secondWave      = 100
local kaqoolAfter     = 100
local mamoolForKaqool = 25
local tellsEach       = 5
local itemChance      = 8 -- 16 of 200 in the capture

local medicines =
{
    xi.item.POTION, xi.item.HI_POTION, xi.item.X_POTION, xi.item.MAX_POTION, xi.item.ETHER, xi.item.HI_ETHER, xi.item.SUPER_ETHER,
    xi.item.PRO_ETHER, xi.item.HI_ELIXIR, xi.item.ELIXIR, xi.item.REMEDY, xi.item.BOTTLE_OF_MANA_BOOST, xi.item.BOTTLE_OF_BODY_BOOST,
    xi.item.DAEDALUS_WING,
}

local gate = '_jup'

local function tellAll(instance, message, ...)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(message, ...)
    end
end

local function bringUp(instance)
    for _, mobId in ipairs(instance:spawnGroup('horde')) do
        local mob = GetMobByID(mobId, instance)
        local foe = mob and content:findNearestFoe(instance, mob)
        if foe then
            mob:updateEnmity(foe)
        end
    end
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.down   = 0
    data.mamool = 0
    data.second = 0
end

function content:onTick(instance, elapsed)
    if elapsed == beginsAt then
        tellAll(instance, ID.text.HORDE_OFFSET)
    end

    if elapsed >= beginsAt then
        bringUp(instance)
    end
end

function content:onMobDefeated(instance, mob)
    local data = instance:getData()
    local name = mob:getName()

    if name == 'Bluethunder_Kaqool_Ja' then
        for _, player in pairs(instance:getChars()) do
            if player:addTempItem(xi.item.MAMOOK_BLACKSCALE_KEY) then
                tellAll(instance, ID.text.FOUND_TEMP_ITEM, xi.item.MAMOOK_BLACKSCALE_KEY)
                break
            end
        end

        return
    elseif name == 'Festive_Firedrake' then
        data.hasWonTwice = true
        tellAll(instance, ID.text.HORDE_OFFSET + 3)
        return
    elseif not string.find(name, '^Molted_') then
        return
    end

    data.down = data.down + 1
    if name == 'Molted_Mamool_Ja' then
        data.mamool = data.mamool + 1
    end

    if data.down % tellsEach == 0 then
        tellAll(instance, ID.text.HORDE_OFFSET + 4, data.down)
    end

    if math.randomInt(1, 100) <= itemChance then
        local item   = utils.randomEntry(medicines)
        local player = utils.randomEntry(instance:getChars())
        if player and player:addTempItem(item) then
            player:messageSpecial(ID.text.FOUND_TEMP_ITEM, item)
        end
    end

    if
        not data.kaqool and
        data.down >= kaqoolAfter and
        data.mamool >= mamoolForKaqool
    then
        data.kaqool = instance:spawnGroup('kaqool')
    end

    if data.down == firstWave then
        for _, molted in pairs(instance:getMobs()) do
            if molted:isAlive() and not molted:isAlly() then
                DespawnMob(molted:getID(), instance)
            end
        end

        tellAll(instance, ID.text.HORDE_OFFSET + 2)
        instance:complete()
    elseif data.down > firstWave and data.down < firstWave + secondWave then
        mob:timer(16000, function()
            bringUp(instance)
        end)
    elseif data.down == firstWave + secondWave then
        instance:spawnGroup('firedrake')
    end
end

-- The run is already won when she gets out, so nothing here waits for onTick.
function content:onTrigger(player, npc)
    if npc:getName() ~= gate then
        return
    end

    local instance = npc:getInstance()
    local data     = instance:getData()
    local lumaayu  = self:findAll(instance, 'Lumaayu')[1]

    if data.isFree then
        return
    end

    if not player:hasItem(xi.item.MAMOOK_BLACKSCALE_KEY, xi.inv.TEMP_ITEMS) then
        player:messageSpecial(ID.text.GATE_IS_LOCKED, xi.item.MAMOOK_BLACKSCALE_KEY)
        lumaayu:showText(lumaayu, ID.text.LUMAAYU_OFFSET + math.randomInt(6, 9))
    elseif instance:completed() then
        data.isFree = true
        player:delItem(xi.item.MAMOOK_BLACKSCALE_KEY, 1, xi.inv.TEMP_ITEMS)
        self:openDoor(instance, gate)
        lumaayu:showText(lumaayu, ID.text.LUMAAYU_OFFSET)
        lumaayu:showText(lumaayu, ID.text.LUMAAYU_OFFSET + 1)
        lumaayu:follow(player, xi.followType.ROAM)

        lumaayu:timer(27000, function()
            tellAll(instance, ID.text.HORDE_OFFSET + 1)
            bringUp(instance)
        end)
    end

    return 0
end

-- 4,200 without her in the capture.
function content:getPoints(instance)
    local data   = instance:getData()
    local points = 2000

    if data.hasWonTwice then
        points = points + 2200
    end

    if data.isFree and self:findAll(instance, 'Lumaayu')[1]:isAlive() then
        points = points + 400
    end

    return math.floor(points / 3)
end

return content
