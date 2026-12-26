-----------------------------------
-- Legion
-- https://wiki.ffo.jp/html/26238.html
--
-- Players get ready in an antechamber. The first one through the portal starts the battle for everyone.
-- Once its time is up, they are back in the antechamber, and leave from there.
-----------------------------------
local ID = zones[xi.zone.MAQUETTE_ABDHALJS_LEGION_A]
-----------------------------------
local content = Instance:new()

-- In the order of the client. The points are for each wave, and the events take players in and back.
local halls = { 'an', 'ki', 'im', 'muru' }

local points = { 60, 390, 330 }

local event =
{
    PORTAL      = 10002,
    TOME        = 10003,
    HALL_PORTAL = 10004,
    TO_HALL     = 10010, -- the others follow
    BACK        = 10015, -- the others follow
}

local timeForBattle     = utils.minutes(30)
local timeInAntechamber = utils.minutes(5)

-- A step for each wave of each hall. Which ones there are depends on the pass.
content.steps = { { name = 'antechamber', groups = {}, exits = { [1] = {} } } }

for number, hall in ipairs(halls) do
    for wave = 1, #points do
        local name = string.format('%s_%d', hall, wave)

        table.insert(content.steps, { name = name, hall = number, wave = wave, delay = wave > 1 and 60 or nil })
        if wave == 1 then
            table.insert(content.steps[1].exits[1], name)
        end
    end
end

local function getHall(instance)
    return halls[instance:getSettings().hall]
end

-- TODO: The pass says which hall it is for. Mayuyu sells it. Until then: !setplayervar <player> LegionHall <1 to 4>
function content:readTrade(player, trade)
    if npcUtil.tradeHasExactly(trade, xi.item.LEGION_PASS) then
        return { hall = utils.clamp(player:getCharVar('LegionHall'), 1, #halls) }, { xi.item.LEGION_PASS, 753, VanadielTime(), 0, 0, 1 }
    end
end

function content:pickSteps(instance, steps)
    local hall   = instance:getSettings().hall
    local picked = {}
    for _, step in ipairs(steps) do
        if not step.hall or step.hall == hall then
            table.insert(picked, step)
        end
    end

    picked[1].exits = { [1] = picked[2].name }

    return picked
end

function content:onCreated(instance, leader)
    local hall = getHall(instance)

    instance:setEntryPos(instance:getWarp(string.format('%s_antechamber', hall)))
    GetNPCByID(ID.npc.ANTECHAMBER_PORTAL, instance):setPos(instance:getWarp(string.format('%s_portal', hall)))
    GetNPCByID(ID.npc.HALL_PORTAL, instance):setPos(instance:getWarp(hall))
    GetNPCByID(ID.npc.LEGION_TOME, instance):setPos(instance:getWarp(string.format('%s_tome', hall)))
end

function content:onTrigger(player, npc)
    local hall = npc:getInstance():getSettings().hall - 1

    if npc:getID() == ID.npc.ANTECHAMBER_PORTAL then
        player:startEvent(event.PORTAL, hall, player:getCurrency('legion_point'))
    elseif npc:getID() == ID.npc.HALL_PORTAL then
        player:startEvent(event.HALL_PORTAL, hall, player:getCurrency('legion_point'))
    elseif npc:getID() == ID.npc.LEGION_TOME then
        player:startEvent(event.TOME, hall, player:getCurrency('legion_point'))
    end
end

function content:onStep(instance, step)
    if step.wave ~= 1 then
        return
    end

    instance:setTimeLeft(timeForBattle + timeInAntechamber)

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.BATTLE_BEGINS, 0)
        player:messageSpecial(ID.text.TIME_TO_COMPLETE, timeForBattle / 60)
    end
end

function content:onStepDone(instance, step)
    if not step.wave then
        return
    end

    for _, player in pairs(instance:getChars()) do
        player:addCurrency('legion_point', points[step.wave])
        player:messageSpecial(ID.text.LEGION_POINTS_OBTAINED, 0, points[step.wave], player:getCurrency('legion_point'))
    end

    -- They have the rest of the time for what is left to do in the hall.
    if step.wave == #points then
        step.exits = {}
    end
end

function content:onTick(instance, elapsed)
    if
        instance:getStage() == 1 or
        instance:getTimeLeft() > timeInAntechamber or
        instance:getLocalVar('isOver') == 1
    then
        return
    end

    instance:setLocalVar('isOver', 1)
    self:stopSteps(instance)

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.TIME_EXPIRED)
        player:startEvent(event.BACK + instance:getSettings().hall - 1)
        player:messageSpecial(ID.text.BATTLE_CONCLUDED, timeInAntechamber / 60)
    end
end

function content:onEventUpdate(player, csid, option, npc)
    local instance = player:getInstance()
    local hall     = instance:getSettings().hall - 1

    if csid == event.TO_HALL + hall then
        return self:warpTo(player, getHall(instance))
    elseif csid == event.BACK + hall then
        return self:warpTo(player, string.format('%s_antechamber', getHall(instance)))
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()

    if csid == event.PORTAL and option == 1 then
        self:takeExit(instance, 1)

        player:messageSpecial(ID.text.ENTERING_HALL, instance:getSettings().hall - 1)
        player:startEvent(event.TO_HALL + instance:getSettings().hall - 1)
    elseif
        csid == event.TOME and option == 1 or
        csid == event.HALL_PORTAL and option == 999
    then
        player:startEvent(10001)
    end
end

return content
