-----------------------------------
-- Assault: Orichalcum Survey
-- !instance 69 orichalcum_survey
-- Objective: Discover orichalcum ore
-- https://wiki.ffo.jp/html/7628.html
--
-- Mulwahah hands out pickaxes, and wants the ore. Once someone has it, the Qiqirn that work here turn on everyone.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

-- From 178 tries in the captures: 1 ore, 13 pebbles, 8 worms, 5 broken pickaxes.
local mining =
{
    tool      = xi.item.PICKAXE,
    emote     = xi.emote.EXCAVATION,
    needsTool = ID.text.MINING_IS_POSSIBLE_HERE,
    nothing   = ID.text.FIND_NOTHING,
    breaks    = ID.text.TEMP_ITEM_BREAKS,
    places    = 'mining_points',
    finds     = { ORE = 1, PEBBLE = 7, WORM = 5, NOTHING = 87 },
}

function content:onCreated(instance, leader)
    self:scatter(instance, 'Mining_Point', mining.places)
end

function content:onFound(player, npc, find)
    local instance = npc:getInstance()

    if find == 'ORE' then
        if not player:addTempItem(xi.item.CHUNK_OF_ORICHALCUM_ORE) then
            return
        end

        player:messageName(ID.text.OBTAINS_TEMP_ITEM, player, xi.item.CHUNK_OF_ORICHALCUM_ORE)

        for _, miner in ipairs(self:findAll(instance, 'Qiqirn_Miner')) do
            miner:setAllegiance(xi.allegiance.MOB)
        end
    elseif find == 'PEBBLE' then
        player:messageName(ID.text.FINDS_ITEM, player, xi.item.PEBBLE)
        player:addTreasure(xi.item.PEBBLE, npc)
    elseif find == 'WORM' then
        local wormId = instance:spawnGroup('worms', 1)[1]
        local worm   = wormId and GetMobByID(wormId, instance)
        if worm then
            worm:setPos(npc:getXPos(), npc:getYPos(), npc:getZPos())
            worm:updateEnmity(player)
            npc:setLocalVar('worm', wormId)
        end
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()

    if npc:getName() == 'Mining_Point' then
        local wormId = npc:getLocalVar('worm')
        local worm   = wormId > 0 and GetMobByID(wormId, instance)
        if worm and worm:isSpawned() then
            player:messageSpecial(ID.text.CANNOT_MINE_NOW)
        else
            self:gather(player, npc, mining)
        end
    elseif npc:getName() == 'Mulwahah' then
        if instance:completed() then
            npc:showText(npc, ID.text.MULWAHAH_OFFSET + 6)
        elseif player:hasItem(xi.item.CHUNK_OF_ORICHALCUM_ORE, xi.inv.TEMP_ITEMS) then
            player:delItem(xi.item.CHUNK_OF_ORICHALCUM_ORE, 1, xi.inv.TEMP_ITEMS)
            npc:showText(npc, ID.text.MULWAHAH_OFFSET + 1, xi.item.CHUNK_OF_ORICHALCUM_ORE)
            npc:showText(npc, ID.text.MULWAHAH_OFFSET + 2)
            instance:complete()
        elseif self:giveTempItem(player, xi.item.PICKAXE) then
            npc:showText(npc, ID.text.MULWAHAH_OFFSET + 4, xi.item.CHUNK_OF_ORICHALCUM_ORE)
        else
            npc:showText(npc, ID.text.MULWAHAH_OFFSET + 3, xi.item.PICKAXE)
        end
    end
end

return content
