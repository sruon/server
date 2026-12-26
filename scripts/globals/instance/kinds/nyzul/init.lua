-----------------------------------
-- Instance class: Nyzul Isle
-- The Rune of Transfer picks each floor, its layout and its objective.
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------
local ID = zones[xi.zone.NYZUL_ISLE]
-----------------------------------

local function pickSetPoint(instance)
    local chars        = instance:getChars()
    local currentFloor = instance:getLocalVar('Nyzul_Current_Floor')

    -- Random the floor layout
    instance:setLocalVar('Nyzul_Isle_FloorLayout', math.randomInt(1, (#xi.nyzul.FloorLayout - 1)))
    instance:setLocalVar('gearObjective', 0)

    -- Condition for floors
    -- hard set objective and floor to boss stage for every 20th floor
    if currentFloor % 20 == 0 then
        instance:setStage(xi.nyzul.objective.ELIMINATE_ENEMY_LEADER)
        instance:setLocalVar('Nyzul_Isle_FloorLayout', 0)
    -- 3.33% for a free floor
    elseif math.randomInt(1, 30) == 1 and instance:getLocalVar('freeFloor') == 0 then -- 3.33% for a free floor
        instance:setStage(xi.nyzul.objective.FREE_FLOOR)
        instance:setLocalVar('freeFloor', 1)

        GetNPCByID(ID.npc.RUNE_OF_TRANSFER_ENTRANCE, instance):timer(9000,
        function(m)
            local currentInstance = m:getInstance()
            currentInstance:setProgress(15)
        end) -- Completes objective for free floor
    else
        -- Build the valid objectives list
        local objective = {}

        for i = xi.nyzul.objective.ELIMINATE_ENEMY_LEADER, xi.nyzul.objective.ELIMINATE_ALL_ENEMIES do
            table.insert(objective, i)
        end

        -- Only remove objectives if not the staging room or free floor
        if instance:getStage() ~= 0 and instance:getStage() ~= 6 then
            table.remove(objective, instance:getStage())
        end

        -- Randomly pick the objective from the generated list
        instance:setStage(utils.randomEntry(objective))

        if math.randomInt(1, 30) <= 5 then
            instance:setLocalVar('gearObjective', math.randomInt(xi.nyzul.gearObjective.AVOID_AGRO, xi.nyzul.gearObjective.DO_NOT_DESTROY))
        end
    end

    -- Setup points to travel to
    local layoutPoint = xi.nyzul.FloorLayout[instance:getLocalVar('Nyzul_Isle_FloorLayout')]
    local posX        = layoutPoint[1] local posY = layoutPoint[2] local posZ = layoutPoint[3]

    -- Set Rune of Transfer to Point
    for npcID = ID.npc.RUNE_OF_TRANSFER_OFFSET, ID.npc.RUNE_OF_TRANSFER_OFFSET + 1 do
        local runeOfTransfer = GetNPCByID(npcID, instance)

        if
            runeOfTransfer and
            runeOfTransfer:getStatus() == xi.status.DISAPPEAR
        then
            runeOfTransfer:setAnimationSub(0)
            runeOfTransfer:setPos(posX, posY, posZ)
            runeOfTransfer:setStatus(xi.status.NORMAL)

            break
        end
    end

    -- Set players to Point and messaging
    for _, players in pairs(chars) do
        players:setPos(posX, posY, posZ)
        players:messageName(ID.text.WELCOME_TO_FLOOR, players, currentFloor, currentFloor)

        if instance:getStage() ~= xi.nyzul.objective.FREE_FLOOR then
            players:messageName(ID.text.OBJECTIVE_TEXT_OFFSET + instance:getStage(), players)
            local gearObjective = instance:getLocalVar('gearObjective')

            if gearObjective > 0 then
                players:messageSpecial(ID.text.ELIMINATE_ALL_ENEMIES + gearObjective)
            end
        end
    end

    -- Set Rune of Transfer Menu
    instance:setLocalVar('menuChoice', math.randomInt(1, 20))
end

---@class TInstanceNyzul : TInstance
InstanceNyzul = InstanceNyzul or Instance:extend()

function InstanceNyzul:onFirstEnter(player, instance)
    player:messageName(ID.text.COMMENCE, player, 51)
    player:messageName(ID.text.TIME_TO_COMPLETE, player, instance:getTimeLimit() / 60)

    player:addTempItem(xi.item.UNDERSEA_RUINS_FIREFLIES)
    player:setCharVar('assaultEntered', 1)
end

function InstanceNyzul:onProgress(instance, progress)
    if progress > 0 and xi.nyzul.handleProgress(instance, progress) then
        xi.nyzul.activateRuneOfTransfer(instance)
    end
end

function InstanceNyzul:onEventUpdate(player, csid, option, npc)
    if csid == 95 then
        local instance = player:getInstance()

        if instance:getLocalVar('runeHandler') == player:getID() then
            pickSetPoint(instance)
        end
    end
end

function InstanceNyzul:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    if csid ~= 95 or instance:getLocalVar('runeHandler') ~= player:getID() then
        return
    end

    xi.nyzul.prepareMobs(instance)
    xi.nyzul.removePathos(instance)
    xi.nyzul.addFloorPathos(instance)
    instance:setLocalVar('runeHandler', 0)
end
