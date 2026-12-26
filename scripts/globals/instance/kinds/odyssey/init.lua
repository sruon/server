-----------------------------------
-- Instance class: Odyssey, Sheol A to C
--
-- Everything is up from the start, and players go where they like. What falls gives izzat, which opens chests and calls up
-- notorious monsters. The vortex on the last floor ends it. https://wiki.ffo.jp/html/37954.html
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

local izzatCap      = 100
local foesPerIzzat  = 5
local izzatPerCamp  = 10 -- for a camp of beastmen
local izzatToSummon = 10
local gilPerFoe     = 5000

-- What the client calls them, what each costs, and the event of the first one.
local chests =
{
    ['Chest'          ] = { cost = 10, event = 1040 },
    ['Coffer'         ] = { cost = 15 },
    ['Aurum_Strongbox'] = { cost = 20 },
}

local junctionEvent = 1030

---@class TInstanceOdyssey : TInstance
InstanceOdyssey = InstanceOdyssey or Instance:extend()

local function showIzzat(player, izzat)
    player:objectiveUtility({ countdown = player:getInstance():getTimeLeft(), bars = { { title = 'Izzat', value = izzat } } })
end

local function addIzzat(instance, amount)
    local data = instance:getData()
    local text = zones[instance:getZone():getID()].text
    data.izzat = utils.clamp(data.izzat + amount, 0, izzatCap)

    for _, player in pairs(instance:getChars()) do
        if amount > 0 then
            player:messageSpecial(text.IZZAT_RECEIVED, amount, data.izzat)
        end

        showIzzat(player, data.izzat)
    end
end

-- The ids after a halo, up to the next one, are its camp.
function InstanceOdyssey:onCreated(instance, leader)
    local data = instance:getData()
    data.izzat = 0
    data.foes  = 0
    data.camps = {}

    local mobs = {}
    for _, mob in pairs(instance:getMobs()) do
        table.insert(mobs, mob)
    end

    table.sort(mobs, function(a, b)
        return a:getID() < b:getID()
    end)

    local camp
    for _, mob in ipairs(mobs) do
        if mob:getName() == 'Agon_Halo' then
            camp = { halo = mob:getID(), foes = {} }
            table.insert(data.camps, camp)
        elseif mob:getName():match('^Agon_') and camp then
            table.insert(camp.foes, mob:getID())
        end
    end
end

function InstanceOdyssey:onFirstEnter(player, instance)
    player:addTempItem(xi.item.MOGLOPHONE)
    showIzzat(player, instance:getData().izzat)
end

function InstanceOdyssey:onMobDefeated(instance, mob)
    local data = instance:getData()

    if mob:getName():match('^Nostos_') then
        data.foes = data.foes + 1
        if data.foes % foesPerIzzat == 0 then
            addIzzat(instance, 1)
        end

        return
    end

    for number, camp in ipairs(data.camps) do
        if
            not camp.isDown and
            self:areDown({ camp.halo, unpack(camp.foes) })(instance)
        then
            camp.isDown = true
            addIzzat(instance, izzatPerCamp)

            -- It has the junction where its halo was.
            local halo     = GetMobByID(camp.halo, instance)
            local junction = GetNPCByID(zones[instance:getZone():getID()].npc.ETHEREAL_JUNCTION_OFFSET + number - 1, instance)
            if halo and junction then
                junction:setPos(halo:getPos())
                junction:setStatus(xi.status.NORMAL)
            end
        end
    end
end

function InstanceOdyssey:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()
    local ID       = zones[player:getZoneID()]
    local chest    = chests[npc:getName()]

    if chest and chest.event then
        player:startEvent(chest.event + npc:getID() - ID.npc.CHEST_OFFSET, data.izzat, chest.cost)
    elseif npc:getName() == 'Ethereal_Junction' then
        player:startEvent(junctionEvent + npc:getID() - ID.npc.ETHEREAL_JUNCTION_OFFSET, data.izzat)
    elseif npc:getName() == 'Otherworldly_Vortex' and not instance:completed() then
        for _, member in pairs(instance:getChars()) do
            npcUtil.giveCurrency(member, 'gil', data.foes * gilPerFoe)
        end

        instance:complete()
    end
end

-- TODO: What is in a chest, and the coffers and strongboxes that can come out of one
function InstanceOdyssey:onEventFinish(player, csid, option, npc)
    local name     = npc and npc:getName() or ''
    local chest    = chests[name]
    local cost     = chest and chest.cost or izzatToSummon
    local isChest  = chest and chest.event and csid >= chest.event and csid < chest.event + 21
    local isSummon = name == 'Ethereal_Junction' and csid >= junctionEvent and csid < junctionEvent + 4
    if
        not isChest and not isSummon or
        option ~= 0 or
        npc:getStatus() ~= xi.status.NORMAL
    then
        return
    end

    local instance = player:getInstance()
    if instance:getData().izzat < cost then
        player:messageSpecial(zones[player:getZoneID()].text.NOT_ENOUGH_IZZAT)
        return
    end

    npc:setStatus(xi.status.DISAPPEAR)
    addIzzat(instance, -cost)

    if isSummon then
        local summoned = instance:spawnGroup('summoned', 1)[1]
        if summoned then
            GetMobByID(summoned, instance):setPos(npc:getPos())
        end
    end
end
