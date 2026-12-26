-----------------------------------
-- Assault: Lebros Supplies
-- !instance 63 lebros_supplies
-- Objective: Deliver the provisions
-- https://wiki.ffo.jp/html/7631.html
--
-- Yazuhma hands out one ration at a time. Twelve stormers want to be full, and what someone gets is worth more or less to them.
-- A stewpot fills everyone nearby.
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------
local content = InstanceAssault:new()

local isFull       = 6 -- BG Wiki has seen 6 be enough. Its page and the FFO Wiki say 7.
local stewpotRange = 20

local rations =
{
    [xi.item.LOAF_OF_WHITE_BREAD   ] = 1,
    [xi.item.BOWL_OF_PEA_SOUP      ] = 2,
    [xi.item.STRIP_OF_BISON_JERKY  ] = 3,
    [xi.item.COEURL_SUB            ] = 4,
    [xi.item.SERVING_OF_BISON_STEAK] = 5,
    [xi.item.SEAFOOD_STEWPOT       ] = isFull,
}

local rationItems = {}
for item in pairs(rations) do
    table.insert(rationItems, item)
end

local function getRation(player)
    for item in pairs(rations) do
        if player:hasItem(item, xi.inv.TEMP_ITEMS) then
            return item
        end
    end
end

local function countHungry(instance)
    local hungry = 0
    for _, stormer in ipairs(content:findAll(instance, 'Imperial_Stormer')) do
        if stormer:getLocalVar('eaten') < isFull then
            hungry = hungry + 1
        end
    end

    return hungry
end

local function serve(player, npc)
    if player:getLocalVar('isServed') == 1 then
        return
    end

    if getRation(player) then
        npc:showText(npc, ID.text.YAZUHMA_OFFSET)
        return
    end

    player:setLocalVar('isServed', 1)
    npc:showText(npc, ID.text.YAZUHMA_OFFSET + 1)
    npc:timer(3000, function(npcArg)
        player:setLocalVar('isServed', 0)
        content:giveTempItem(player, utils.randomEntry(rationItems))

        local hungry = countHungry(npcArg:getInstance())
        if hungry >= 7 then
            npcArg:showText(npcArg, ID.text.YAZUHMA_OFFSET + 3)
        elseif hungry >= 4 then
            npcArg:showText(npcArg, ID.text.YAZUHMA_OFFSET + 4)
        elseif hungry >= 2 then
            npcArg:showText(npcArg, ID.text.YAZUHMA_OFFSET + 5)
        else
            npcArg:showText(npcArg, ID.text.YAZUHMA_OFFSET + 6)
        end
    end)
end

local function feed(player, npc)
    local instance = npc:getInstance()
    local wasFull  = npc:getLocalVar('eaten') >= isFull
    local ration   = getRation(player)

    if not ration then
        npc:showText(npc, ID.text.STORMER_OFFSET + (wasFull and 3 or 2))
        return
    end

    player:delItem(ration, 1, xi.inv.TEMP_ITEMS)
    npc:showText(npc, ID.text.STORMER_OFFSET + (wasFull and 1 or 0))
    npc:setLocalVar('eaten', npc:getLocalVar('eaten') + rations[ration])

    if ration == xi.item.SEAFOOD_STEWPOT then
        for _, stormer in ipairs(content:findAll(instance, 'Imperial_Stormer')) do
            if stormer:checkDistance(npc) < stewpotRange then
                stormer:setLocalVar('eaten', isFull)
            end
        end
    end

    if countHungry(instance) == 0 then
        instance:complete()
    end
end

function content:onTrigger(player, npc)
    if npc:getName() == 'Imperial_Stormer' then
        feed(player, npc)
    elseif npc:getName() == 'Yazuhma' then
        if npc:getInstance():completed() then
            npc:showText(npc, ID.text.YAZUHMA_OFFSET + 7)
        else
            serve(player, npc)
        end
    end
end

return content
