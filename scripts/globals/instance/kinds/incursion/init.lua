-----------------------------------
-- Instance class: Incursion
--
-- Six bosses in rooms of their own, in any order. A run goes on until its time is up, there is no other end.
-- https://wiki.ffo.jp/html/31752.html
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------
local ID = zones[xi.zone.CIRDAS_CAVERNS_U]

-- TODO: Grrk-Frut the Charlatan raises it. Until then: !setplayervar <player> IncursionLevel <levels above the first>
local levelVar = 'IncursionLevel'

-- Capture needed: 141 in 435 kills, at levels nobody wrote down.
local cofferChance = 32

-- The last boss, by the levels above the first one.
local lastBosses =
{
    { from = 10, group = 'vanquisher' },
    { from = 5,  group = 'gramk_droog' },
    { from = 0,  group = 'brash' },
}

-- In the order of the client's menu, which has the hall first.
local rooms =
{
    { warp = 'ymmr_ulvid',  boss = 'Ymmr-Ulvid_Gloomlight',   keyItem = xi.keyItem.YMMR_ULVIDS_NECKLACE,     coffer = xi.item.YMMR_ULVIDS_GRAND_COFFER  },
    { warp = 'ignor_mnt',   boss = 'Ignor-Mnt_Stealthslayer', keyItem = xi.keyItem.IGNOR_MNTS_BRACELET,      coffer = xi.item.IGNOR_MNTS_GRAND_COFFER   },
    { warp = 'durs_vike',   boss = 'Durs-Vike_Deathspell',    keyItem = xi.keyItem.DURS_VIKES_EARRING,       coffer = xi.item.DURS_VIKES_GRAND_COFFER   },
    { warp = 'tryl_wuj',    boss = 'Tryl-Wuj_Wingrip',        keyItem = xi.keyItem.TRYL_WUJS_BELT,           coffer = xi.item.TRYL_WUJS_GRAND_COFFER    },
    { warp = 'liij_vok',    boss = 'Liij-Vok_Waxwane',        keyItem = xi.keyItem.PAIR_OF_LIIJ_VOKS_GLOVES, coffer = xi.item.LIIJ_VOKS_GRAND_COFFER    },
    { warp = 'gramk_droog', boss = 'Gramk-Droog',             keyItem = xi.keyItem.GRAMK_DROOGS_CIRCLET,     coffer = xi.item.GRAMK_DROOGS_GRAND_COFFER },
}

local firstEvent = 10 -- of the transmitter in the hall, the others follow
local hall       = 1

---@class TInstanceIncursion : TInstance
InstanceIncursion = InstanceIncursion or Instance:extend()

-- A key item of the leader opens the way to that room for everyone.
local function getOpenRooms(instance)
    local leader = GetPlayerByID(instance:getLocalVar('leader'))
    local open   = 0

    for index, room in ipairs(rooms) do
        if
            leader and
            leader:hasKeyItem(room.keyItem)
        then
            open = utils.mask.setBit(open, index - 1, true)
        end
    end

    return open
end

local function giveToAll(instance, itemId, quantity)
    for _, player in pairs(instance:getChars()) do
        npcUtil.giveItem(player, { { itemId, quantity } })
    end
end

function InstanceIncursion:prepare(player, entry)
    entry.settings.level = player:getCharVar(levelVar)

    return true
end

function InstanceIncursion:onCreated(instance, leader)
    for index = 0, #rooms do
        local transmitter = GetNPCByID(ID.npc.RUSTED_TRANSMITTER_OFFSET + index, instance)

        transmitter:addListener('ON_TRIGGER', 'INCURSION_TRANSMITTER', function(player)
            local open = getOpenRooms(instance)
            if open == 0 then
                player:messageSpecial(ID.text.DEVICE_FAILS_TO_RESPOND)
                return
            end

            -- The upper bits hide the room it stands in.
            player:startEvent(firstEvent + index, open + bit.lshift(1, #rooms + index))
        end)
    end

    -- Each boss has two of its adherents with it.
    for _, room in ipairs(rooms) do
        instance:spawnGroup(string.format('%s_adherents', room.warp), 2)
    end

    for _, lastBoss in ipairs(lastBosses) do
        if instance:getSettings().level >= lastBoss.from then
            instance:spawnGroup(lastBoss.group)
            break
        end
    end
end

-- TODO: More than six players make the monsters tougher
function InstanceIncursion:onMobSpawn(instance, mob)
    mob:setMobLevel(mob:getMainLvl() + instance:getSettings().level)
end

function InstanceIncursion:onMobDefeated(instance, mob)
    local level = instance:getSettings().level

    for _, room in ipairs(rooms) do
        if string.find(mob:getName(), room.boss, 1, true) then
            giveToAll(instance, room.coffer, 1)

            for _, player in pairs(instance:getChars()) do
                if player:getCharVar(levelVar) <= level then
                    npcUtil.giveKeyItem(player, room.keyItem)
                end
            end

            return
        end
    end

    local coffers = 0
    for _ = 0, level do
        if math.randomInt(1, 100) <= cofferChance then
            coffers = coffers + 1
        end
    end

    if coffers > 0 then
        giveToAll(instance, xi.item.GRAND_VELKK_COFFER, coffers)
    end
end

function InstanceIncursion:onEventUpdate(player, csid, option, npc)
    if
        csid < firstEvent or
        csid > firstEvent + #rooms
    then
        return
    end

    local room = rooms[option - hall]
    if
        room and
        utils.mask.getBit(getOpenRooms(player:getInstance()), option - hall - 1)
    then
        return self:warpTo(player, room.warp)
    end

    -- The client asks once before it moves.
    if option <= hall + #rooms then
        return self:warpTo(player, 'hall')
    end
end
