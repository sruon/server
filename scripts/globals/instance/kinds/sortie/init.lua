-----------------------------------
-- Instance class: Sortie
--
-- Four sectors with a basement under each. Everything is up from the start, and players go where they like.
-- What they do brings up chests (goals.lua). The temporary items in those open gates, devices, bitzers and the bosses' room.
-- https://wiki.ffo.jp/html/38599.html
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------
local goals = require('scripts/globals/instance/kinds/sortie/goals')
-----------------------------------

local sectors =
{
    {
        name = 'A', boss = 'Ghatjot',
        key  = xi.item.RAKAZNAR_KEY_A, plate = xi.item.RAKAZNAR_PLATE_A, sheet = xi.item.RAKAZNAR_SHEET_A,
        shard = xi.item.RAKAZNAR_SHARD_A, metal = xi.item.RAKAZNAR_METAL_A, lowerShard = xi.item.RAKAZNAR_SHARD_E,
    },
    {
        name = 'B', boss = 'Leshonn',
        key  = xi.item.RAKAZNAR_KEY_B, plate = xi.item.RAKAZNAR_PLATE_B, sheet = xi.item.RAKAZNAR_SHEET_B,
        shard = xi.item.RAKAZNAR_SHARD_B, metal = xi.item.RAKAZNAR_METAL_B, lowerShard = xi.item.RAKAZNAR_SHARD_F,
    },
    {
        name = 'C', boss = 'Skomora',
        key  = xi.item.RAKAZNAR_KEY_C, plate = xi.item.RAKAZNAR_PLATE_C, sheet = xi.item.RAKAZNAR_SHEET_C,
        shard = xi.item.RAKAZNAR_SHARD_C, metal = xi.item.RAKAZNAR_METAL_C, lowerShard = xi.item.RAKAZNAR_SHARD_G,
    },
    {
        name = 'D', boss = 'Degei',
        key  = xi.item.RAKAZNAR_KEY_D, plate = xi.item.RAKAZNAR_PLATE_D, sheet = xi.item.RAKAZNAR_SHEET_D,
        shard = xi.item.RAKAZNAR_SHARD_D, metal = xi.item.RAKAZNAR_METAL_D, lowerShard = xi.item.RAKAZNAR_SHARD_H,
    },
}

-- The first event of each kind of object, the others follow in the order of the sectors.
local event =
{
    DEVICE      = 1000, -- the one at the start
    GADGET      = 1005,
    GADGET_BACK = 1009,
    BITZER      = 1010,
    BITZER_BACK = 1014,
}

local respawnOption   = 6
local bossGallimaufry = 2000
local music           = { UPPER = 35, LOWER = 36 }

---@class TInstanceSortie : TInstance
InstanceSortie = InstanceSortie or Instance:extend()

local function hasTemporary(player, itemId)
    return player:hasItem(itemId, xi.inv.TEMP_ITEMS)
end

local function addGallimaufry(instance, amount)
    local text = zones[instance:getZone():getID()].text
    for _, player in pairs(instance:getChars()) do
        player:addCurrency('gallimaufry', amount)
        player:messageSpecial(text.GALLIMAUFRY_RECEIVED, amount, player:getCurrency('gallimaufry'))
    end
end

local function giveTemporary(instance, itemId)
    local text = zones[instance:getZone():getID()].text
    for _, player in pairs(instance:getChars()) do
        if not hasTemporary(player, itemId) then
            player:addTempItem(itemId)
            player:messageSpecial(text.TEMPORARY_ITEM_OBTAINED, itemId)
        end
    end
end

-- How many chests of a sector are up, and whether the one of all four is.
local function reportChests(instance, sector)
    local text  = zones[instance:getZone():getID()].text
    local shown = instance:getData().shown
    local count = 0
    for name in pairs(shown) do
        if name:match('#(%a)') == sector.name then
            count = count + 1
        end
    end

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(text[string.format('CHESTS_OF_%s', sector.name)], count, 8, shown['Aurum_Coffer'] and 1 or 0, 1)
    end
end

local function tellGoals(instance, what, at, info)
    local data = instance:getData()
    for name, goal in pairs(goals.list) do
        local on = type(goal.on) == 'table' and goal.on or { goal.on }

        data.states[name] = data.states[name] or {}
        if
            not data.shown[name] and
            utils.contains(what, on) and
            goal.isDone(data.states[name], what, info)
        then
            data.shown[name] = true

            for _, npc in pairs(instance:getNpcs()) do
                if npc:getName() == name then
                    npc:setPos(at:getPos())
                    npc:setStatus(xi.status.NORMAL)
                end
            end

            for _, sector in ipairs(sectors) do
                if name:match('#(%a)') == sector.name then
                    reportChests(instance, sector)
                end
            end
        end
    end
end

function InstanceSortie:onCreated(instance, leader)
    local data  = instance:getData()
    data.states = {}
    data.shown  = {}

    for _, mob in pairs(instance:getMobs()) do
        mob:addListener('TAKE_DAMAGE', 'SORTIE_DAMAGE', function(mobArg, amount, attacker, attackType)
            mobArg:setLocalVar('lastAttackType', attackType)
        end)

        mob:addListener('WEAPONSKILL_TAKE', 'SORTIE_WEAPONSKILL', function(attacker, mobArg)
            mobArg:setLocalVar('weaponSkilled', 1)
        end)
    end
end

function InstanceSortie:onFirstEnter(player, instance)
    player:addKeyItem(xi.keyItem.DULL_RAKAZNARIAN_PLATE)
    player:countdown(instance:getTimeLeft())

    player:addListener('MAGIC_TAKE', 'SORTIE_SPELL', function(playerArg)
        local current = playerArg:getInstance()
        if current and current:getData().shown then
            tellGoals(current, 'spell', playerArg, { player = playerArg })
        else
            playerArg:removeListener('SORTIE_SPELL')
        end
    end)
end

function InstanceSortie:onMobSpawn(instance, mob)
    mob:setLocalVar('lastAttackType', 0)
    mob:setLocalVar('weaponSkilled', 0)
end

function InstanceSortie:onMobDefeated(instance, mob)
    for _, sector in ipairs(sectors) do
        if mob:getName() == sector.boss then
            addGallimaufry(instance, bossGallimaufry)
            giveTemporary(instance, sector.lowerShard)

            for _, player in pairs(instance:getChars()) do
                player:delItem(sector.shard, 1, xi.inv.TEMP_ITEMS)
                player:delItem(sector.metal, 1, xi.inv.TEMP_ITEMS)
            end

            return
        end
    end

    -- TODO: Less for those that came back
    if goals.notorious[mob:getName()] then
        addGallimaufry(instance, 15 * mob:getMainLvl() - 1635)
    else
        addGallimaufry(instance, 3 * mob:getMainLvl() - 327)
    end

    tellGoals(instance, 'kill', mob,
    {
        mob           = mob,
        sector        = goals.getSector(mob),
        byMagic       = mob:getLocalVar('lastAttackType') == xi.attackType.MAGICAL,
        byWeaponSkill = mob:getLocalVar('weaponSkilled') == 1,
    })
end

local function openChest(instance, npc)
    local goal = goals.list[npc:getName()]

    npc:setStatus(xi.status.DISAPPEAR)
    addGallimaufry(instance, goal.gallimaufry)

    if goal.temporary then
        giveTemporary(instance, goal.temporary)
    end
end

-- Hides the devices whose plate nobody gave this player, and the one they are at.
local function getHiddenDevices(player, at)
    local hidden = bit.lshift(1, at)
    for index, sector in ipairs(sectors) do
        if not hasTemporary(player, sector.plate) then
            hidden = bit.bor(hidden, bit.lshift(1, index))
        end
    end

    -- Nothing comes back at the start.
    if at == 0 then
        hidden = bit.bor(hidden, bit.lshift(1, respawnOption - 1))
    end

    return hidden
end

local function getHiddenBitzers(player)
    local hidden = 0
    for index, sector in ipairs(sectors) do
        if not hasTemporary(player, sector.sheet) then
            hidden = bit.bor(hidden, bit.lshift(1, index - 1))
        end
    end

    return hidden
end

function InstanceSortie:onTrigger(player, npc)
    local instance = npc:getInstance()
    local name     = npc:getName()

    if goals.list[name] then
        openChest(instance, npc)
        return
    end

    local kind, letter = name:match('^(.-)_#(%a)')
    local index        = letter and string.byte(letter) - string.byte('A') + 1 or 0
    local sector       = sectors[index]

    if kind == 'Gate' then
        tellGoals(instance, 'gate', player, { player = player, name = name })
    elseif kind == 'Locked_Gate' then
        if not hasTemporary(player, sector.key) then
            return 0
        end

        tellGoals(instance, 'gate', player, { player = player, name = name })
    elseif name == 'Diaphanous_Device' or kind == 'Diaphanous_Device' then
        player:startEvent(event.DEVICE + index, index, getHiddenDevices(player, index), 0, 1)
    elseif name == 'Diaphanous_Gadget' then
        player:startEvent(event.GADGET_BACK, instance:getLocalVar('bossSector'))
    elseif kind == 'Diaphanous_Gadget' and sector then
        if hasTemporary(player, sector.shard) then
            player:startEvent(event.GADGET + index - 1, 13, 0, 0, 1)
        end
    elseif name == 'Diaphanous_Bitzer' then
        player:startEvent(event.BITZER_BACK, 0, getHiddenBitzers(player), 0, 2)
    elseif kind == 'Diaphanous_Bitzer' then
        tellGoals(instance, 'bitzer', player, { player = player, sector = letter })

        if hasTemporary(player, sector.sheet) then
            player:startEvent(event.BITZER + index - 1, index - 1, 0, 0, 1)
        end
    end
end

-- Where an option leads, or nil when it is not open to this player.
local function getDestination(player, csid, option)
    if csid >= event.DEVICE and csid < event.GADGET then
        local sector = sectors[option - 1]
        if option == 1 then
            return 'start'
        elseif sector and hasTemporary(player, sector.plate) then
            return string.format('device_%s', sector.name:lower())
        end
    elseif csid >= event.GADGET and csid < event.GADGET_BACK then
        local sector = sectors[csid - event.GADGET + 1]
        if option == 1 and hasTemporary(player, sector.shard) then
            return 'boss'
        end
    elseif csid == event.GADGET_BACK then
        local sector = sectors[player:getInstance():getLocalVar('bossSector')]

        return sector and string.format('gadget_%s', sector.name:lower())
    elseif csid >= event.BITZER and csid < event.BITZER_BACK then
        local sector = sectors[csid - event.BITZER + 1]
        if hasTemporary(player, sector.sheet) then
            return string.format('basement_%s', sector.name:lower())
        end
    elseif csid >= event.BITZER_BACK and csid < event.BITZER_BACK + #sectors then
        local sector = sectors[option - #sectors]
        if sector and hasTemporary(player, sector.sheet) then
            return string.format('bitzer_%s', sector.name:lower())
        end
    end
end

function InstanceSortie:onEventUpdate(player, csid, option, npc)
    local instance    = player:getInstance()
    local destination = getDestination(player, csid, option)
    if not destination then
        return 0
    end

    if destination == 'boss' then
        local number = csid - event.GADGET + 1

        instance:setLocalVar('bossSector', number)
        instance:spawnGroup(string.format('boss_%s', sectors[number].name:lower()))
    end

    local isBasement = destination:match('^basement') ~= nil
    for slot = 0, 3 do
        player:changeMusic(slot, isBasement and music.LOWER or music.UPPER)
    end

    return self:warpTo(player, destination)
end

function InstanceSortie:onEventFinish(player, csid, option, npc)
    local sector = sectors[csid - event.DEVICE]
    if not sector or option ~= respawnOption then
        return
    end

    local instance = player:getInstance()
    for _, mob in pairs(instance:getMobs()) do
        if goals.getSector(mob) == sector.name and not mob:isSpawned() then
            SpawnMob(mob:getID(), instance)
        end
    end
end
