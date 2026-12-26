-----------------------------------
-- Assault: Counting Sheep
-- !instance 69 counting_sheep
-- Objective: Buy black sheep
-- https://ffxiclopedia.fandom.com/wiki/Counting_Sheep
--
-- Karakul stand behind walls of ice. A Qiqirn Shepherd who was paid follows, and blows up the ice he is brought to.
-- Ore becomes coins and plants become food at the start, and a coin can be bet. Won with the first karakul, and each pays more.
-- TODO: The places of three of the five. Only two were in the capture.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

local diceEvent = 103

-- From 65 tries in the capture: 1 copper, 2 silver.
local mining =
{
    tool      = xi.item.PICKAXE,
    emote     = xi.emote.EXCAVATION,
    needsTool = ID.text.MINING_IS_POSSIBLE_HERE,
    nothing   = ID.text.FIND_NOTHING,
    breaks    = ID.text.TEMP_ITEM_BREAKS,
    places    = 'mining_points',
    finds     =
    {
        [xi.item.CHUNK_OF_COPPER_ORE] = 4,
        [xi.item.CHUNK_OF_SILVER_ORE] = 3,
        [xi.item.CHUNK_OF_GOLD_ORE  ] = 2,
        NOTHING                       = 91,
    },
}

-- From 13 tries: 3 plants.
local harvesting =
{
    tool      = xi.item.SICKLE,
    emote     = xi.emote.HARVESTING,
    needsTool = ID.text.HARVESTING_IS_POSSIBLE_HERE,
    nothing   = ID.text.HARVEST_NOTHING,
    breaks    = ID.text.SICKLE_BREAKS,
    places    = 'harvesting_points',
    finds     =
    {
        [xi.item.CLUMP_OF_BEAUGREENS] = 8,
        [xi.item.FROST_TURNIP       ] = 8,
        [xi.item.SNOW_LILY          ] = 8,
        NOTHING                       = 76,
    },
}

local coins =
{
    [xi.item.CHUNK_OF_COPPER_ORE] = xi.item.IMPERIAL_BRONZE_PIECE,
    [xi.item.CHUNK_OF_SILVER_ORE] = xi.item.IMPERIAL_SILVER_PIECE,
    [xi.item.CHUNK_OF_GOLD_ORE  ] = xi.item.IMPERIAL_GOLD_PIECE,
}

local food =
{
    [xi.item.CLUMP_OF_BEAUGREENS] = xi.item.BUNCH_OF_PAMAMAS,
    [xi.item.FROST_TURNIP       ] = xi.item.DATE,
    [xi.item.SNOW_LILY          ] = xi.item.FLASK_OF_PAMAMA_AU_LAIT,
}

-- What it takes to hire a shepherd, in twentieths.
local wages =
{
    [xi.item.IMPERIAL_BRONZE_PIECE] = 1,
    [xi.item.IMPERIAL_SILVER_PIECE] = 5,
    [xi.item.IMPERIAL_GOLD_PIECE  ] = 20,
}

local iceDoors =
{
    [ID.npc.ICE_CAGE + 3] = '_jxi',
    [ID.npc.ICE_CAGE + 4] = '_jxj',
}

local fullWage     = 20
local wantsFood    = 25 -- Percent, after each blast. Capture needed.
local holdsUp      = 50 -- Percent. The ice took two blasts in the capture.
local secondsBlast = 12

local function takeTempItem(player, item)
    if not player:hasItem(item, xi.inv.TEMP_ITEMS) then
        return false
    end

    player:delItem(item, 1, xi.inv.TEMP_ITEMS)

    return true
end

function content:onCreated(instance, leader)
    self:scatter(instance, 'Mining_Point', mining.places)
    self:scatter(instance, 'Harvesting_Point', harvesting.places)

    local data = instance:getData()
    data.sheep     = 0
    data.shepherds = {}

    for _, shepherd in ipairs(self:findAll(instance, 'Qiqirn_Shepherd')) do
        shepherd:initNpcAi()
        data.shepherds[shepherd:getID()] = { paid = 0 }
    end
end

function content:onFound(player, npc, find)
    if player:addTempItem(find) then
        player:messageName(ID.text.FINDS_ITEM, player, find)
    end
end

-- Hands out the tool, or takes what was found with it.
local function exchange(player, npc, tool, goods, offers)
    for found, pay in pairs(goods) do
        if takeTempItem(player, found) then
            npc:showText(npc, ID.text.EXCHANGE_OFFSET + offers.pays, found, pay)
            content:giveTempItem(player, pay)
            return
        end
    end

    if player:hasItem(tool, xi.inv.TEMP_ITEMS) then
        npc:showText(npc, ID.text.EXCHANGE_OFFSET + offers.hasOne, tool)
    else
        npc:showText(npc, ID.text.EXCHANGE_OFFSET + offers.gives, tool)
        content:giveTempItem(player, tool)
    end
end

local function payShepherd(player, npc, state)
    if state.wants then
        if takeTempItem(player, state.wants) then
            npc:showText(npc, ID.text.SHEPHERD_OFFSET + 10, state.wants)
            npc:showText(npc, ID.text.SHEPHERD_OFFSET + 13)
            state.wants = nil
        else
            npc:showText(npc, ID.text.SHEPHERD_OFFSET + (state.wants == xi.item.FLASK_OF_PAMAMA_AU_LAIT and 9 or 8), state.wants)
        end

        return
    end

    if state.follows then
        npc:showText(npc, ID.text.SHEPHERD_OFFSET + 3)
        return
    end

    local hasPaid = false
    for coin, worth in pairs(wages) do
        if state.paid < fullWage and takeTempItem(player, coin) then
            state.paid = state.paid + worth
            hasPaid    = true
        end
    end

    if state.paid >= fullWage then
        state.paid    = 0
        state.follows = player:getID()
        npc:showText(npc, ID.text.SHEPHERD_OFFSET + 2)
        npc:showText(npc, ID.text.SHEPHERD_OFFSET + 3)
    elseif hasPaid or state.paid > 0 then
        npc:showText(npc, ID.text.SHEPHERD_OFFSET + 1)
    else
        npc:showText(npc, ID.text.SHEPHERD_OFFSET, xi.item.IMPERIAL_GOLD_PIECE, xi.item.IMPERIAL_SILVER_PIECE, xi.item.IMPERIAL_BRONZE_PIECE)
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local data     = instance:getData()
    local name     = npc:getName()

    if name == 'Mining_Point' then
        self:gather(player, npc, mining)
    elseif name == 'Harvesting_Point' then
        self:gather(player, npc, harvesting)
    elseif name == 'Qiqirn_Mine_Baron' then
        exchange(player, npc, xi.item.PICKAXE, coins, { hasOne = 0, gives = 1, pays = 2 })
    elseif name == 'Qiqirn_Greengrocer' then
        exchange(player, npc, xi.item.SICKLE, food, { hasOne = 3, gives = 4, pays = 6 })
    elseif name == 'Qiqirn_Dealer' then
        if player:hasItem(xi.item.IMPERIAL_SILVER_PIECE, xi.inv.TEMP_ITEMS) then
            player:startEvent(diceEvent)
        else
            npc:showText(npc, ID.text.EXCHANGE_OFFSET + 10, xi.item.IMPERIAL_SILVER_PIECE)
        end
    elseif name == 'Qiqirn_Shepherd' then
        payShepherd(player, npc, data.shepherds[npc:getID()])
    elseif name == 'Karakul' then
        npc:setStatus(xi.status.DISAPPEAR)
        data.sheep = data.sheep + 1

        if not instance:completed() then
            instance:complete()
        end
    end
end

-- The client throws the dice.
function content:onEventFinish(player, csid, option, npc)
    if
        csid == diceEvent and
        takeTempItem(player, xi.item.IMPERIAL_SILVER_PIECE) and
        option == 1
    then
        self:giveTempItem(player, xi.item.IMPERIAL_GOLD_PIECE)
    end
end

function content:onTick(instance, elapsed)
    local data = instance:getData()

    for shepherdId, state in pairs(data.shepherds) do
        local shepherd = GetNPCByID(shepherdId, instance)
        local player   = state.follows and GetPlayerByID(state.follows)

        if state.blastAt then
            if elapsed >= state.blastAt then
                state.blastAt = nil

                if math.randomInt(1, 100) <= holdsUp then
                    shepherd:showText(shepherd, ID.text.SHEPHERD_OFFSET + 7)
                else
                    GetNPCByID(state.cage, instance):setStatus(xi.status.DISAPPEAR)
                    self:openDoor(instance, iceDoors[state.cage])
                    state.follows = nil
                end

                if state.follows and math.randomInt(1, 100) <= wantsFood then
                    state.wants = utils.randomEntry({ xi.item.BUNCH_OF_PAMAMAS, xi.item.DATE, xi.item.FLASK_OF_PAMAMA_AU_LAIT })
                    shepherd:showText(shepherd, ID.text.SHEPHERD_OFFSET + (state.wants == xi.item.FLASK_OF_PAMAMA_AU_LAIT and 9 or 8), state.wants)
                end
            end
        elseif state.follows and not state.wants then
            for _, cage in ipairs(self:findAll(instance, 'Ice_Cage')) do
                if
                    cage:getStatus() == xi.status.NORMAL and
                    shepherd:checkDistance(cage) < 8
                then
                    state.cage    = cage:getID()
                    state.blastAt = elapsed + secondsBlast
                    shepherd:clearPath()
                    shepherd:showText(shepherd, ID.text.SHEPHERD_OFFSET + 4)
                    shepherd:showText(shepherd, ID.text.SHEPHERD_OFFSET + 6)
                    break
                end
            end

            if not state.blastAt and player and player:getInstance() then
                self:walkAfter(shepherd, player, 3)
            end
        end
    end
end

-- 1,500 for the first in the capture.
function content:getPoints(instance)
    return math.floor((1000 + 500 * instance:getData().sheep) / 3)
end

return content
