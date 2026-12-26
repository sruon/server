-----------------------------------
-- Assault: Desperately Seeking Cephalopods
-- !instance 55 desperately_seeking_cephalopods
-- Objective: Collect ahtapot
-- https://wiki.ffo.jp/html/8570.html
--
-- Everything that bites is a monster. The orobon with the ahtapot only bites near one of four fishers, who talk about their luck
-- once enough was caught. The Qiqirn have rods and lures. Won when Ulbuun gets the ahtapot.
-- Only works with FISHING_ENABLE in settings/map.lua.
-- TODO: The hints about which inlet
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

local introEvent  = 104
local talksAfter  = 5  -- JP Wiki: 5 to 7
local luckyWithin = 35 -- Capture needed
local luckyChance = 40 -- Capture needed

local junk =
{
    ID.mob.FISHED_OFFSET,     -- Giant Pugil
    ID.mob.FISHED_OFFSET + 1, -- Puffer Pugil
    ID.mob.FISHED_OFFSET + 2, -- Clipper
    ID.mob.FISHED_OFFSET + 3, -- Snipper
    ID.mob.FISHED_OFFSET + 4, -- Kraken
}

-- What each says when they are busy, when it is not their spot, and when it is.
local fishers =
{
    Walagarim = { ID.text.FISHERS_OFFSET, ID.text.FISHERS_OFFSET + 1, ID.text.FISHERS_OFFSET + 2 },
    Bhjaama   = { ID.text.FISHERS_OFFSET + 7, ID.text.FISHERS_OFFSET + 8, ID.text.FISHERS_OFFSET + 9 },
    Zawahf    = { ID.text.FISHERS_OFFSET + 14, ID.text.FISHERS_OFFSET + 15, ID.text.FISHERS_OFFSET + 16 },
    Zshahda   = { ID.text.FISHERS_OFFSET + 21, ID.text.FISHERS_OFFSET + 22, ID.text.FISHERS_OFFSET + 23 },
}

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.caught = 0
    data.lucky  = utils.randomEntry({ 'Walagarim', 'Bhjaama', 'Zawahf', 'Zshahda' })
end

function content:onFishingCheck(player, areaId)
    local instance = player:getInstance()
    local data     = instance:getData()
    local fisher   = self:findAll(instance, data.lucky)[1]
    if
        not data.hasOrobon and
        player:checkDistance(fisher) < luckyWithin and
        math.randomInt(1, 100) <= luckyChance
    then
        return { ID.mob.FISHED_OFFSET + 5 }
    end

    return { utils.randomEntry(junk) }
end

function content:onMobDefeated(instance, mob)
    local data = instance:getData()
    if utils.contains(mob:getID(), junk) then
        data.caught = data.caught + 1
    elseif mob:getName() == 'Orobon' then
        data.hasOrobon = true

        -- Everyone in the capture was alone. The JP Wiki has it go to the one who deals the last blow.
        for _, player in pairs(instance:getChars()) do
            if player:addTempItem(xi.item.AHTAPOT) then
                player:messageSpecial(ID.text.AHTAPOT_FOUND, xi.item.AHTAPOT)
                break
            end
        end
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()
    local lines    = fishers[npc:getName()]

    if lines then
        if data.caught < talksAfter then
            npc:showText(npc, lines[1])
        elseif data.hasOrobon or npc:getName() ~= data.lucky then
            npc:showText(npc, lines[2])
        else
            npc:showText(npc, lines[3])
        end
    elseif npc:getName() == 'Ulbuun' then
        if instance:completed() then
            npc:showText(npc, ID.text.ULBUUN_OFFSET + 5)
        elseif player:hasItem(xi.item.AHTAPOT, xi.inv.TEMP_ITEMS) then
            player:delItem(xi.item.AHTAPOT, 1, xi.inv.TEMP_ITEMS)
            npc:showText(npc, ID.text.ULBUUN_OFFSET + 4)
            instance:complete()
        elseif player:getLocalVar('metUlbuun') == 1 then
            npc:showText(npc, ID.text.ULBUUN_OFFSET + 3)
        else
            player:startEvent(introEvent)
        end
    end
end

function content:onEventFinish(player, csid, option, npc)
    if csid == introEvent then
        player:setLocalVar('metUlbuun', 1)
    end
end

return content
