-----------------------------------
-- Assault: Azure Experiments
-- !instance 69 azure_experiments
-- Objective: Become a test subject
-- https://ffxiclopedia.fandom.com/wiki/Azure_Experiments
--
-- Nareema grafts something onto everyone, four times. After each one, Lamiae come up in one of four places and have to fall.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

local places = { 'west', 'north_west', 'east', 'south' }

local rounds =
{
    { event = 105, lines = { 0, 1 } },
    { event = 107, lines = { 2 } },
    { event = 108, lines = { 3 } },
    { event = 109, lines = { 4 } },
}

-- In the order of their messages. The next one takes the last one's place.
local grafts =
{
    { { xi.effect.ATTACK_BOOST, 100 }, { xi.effect.SLOW, 5000 } }, -- Goobbue
    { { xi.effect.HASTE, 1500 }, { xi.effect.ATTACK_DOWN, 50 } },  -- Dragonfly. Capture needed for the power.
    { { xi.effect.FAST_CAST, 50 }, { xi.effect.MAX_MP_DOWN, 50 } }, -- Opo-opo. Capture needed for the power.
    { { xi.effect.FLEE, 10000 }, { xi.effect.MAX_HP_DOWN, 50 } },   -- Raptor
}

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.places = utils.shuffle(places)
    data.round  = 0

    self:findAll(instance, 'Nareema')[1]:initNpcAi()
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Nareema' then
        return
    end

    local instance = npc:getInstance()
    local data     = instance:getData()
    if instance:completed() then
        npc:showText(npc, ID.text.NAREEMA_OFFSET + 11)
    elseif data.isUp then
        npc:showText(npc, ID.text.NAREEMA_OFFSET + 5)
    else
        player:startEvent(rounds[data.round + 1].event)
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    local data     = instance:getData()
    local round    = rounds[data.round + 1]
    if data.isUp or not round or csid ~= round.event then
        return
    end

    data.round  = data.round + 1
    data.isUp   = true
    data.leader = data.leader or player:getID()

    for _, line in ipairs(round.lines) do
        npc:showText(npc, ID.text.NAREEMA_OFFSET + line)
    end

    local graft = math.randomInt(1, #grafts)
    for _, member in pairs(instance:getChars()) do
        for _, effects in ipairs(grafts) do
            for _, effect in ipairs(effects) do
                member:delStatusEffectSilent(effect[1])
            end
        end

        for _, effect in ipairs(grafts[graft]) do
            member:addStatusEffect(effect[1], { power = effect[2], duration = instance:getTimeLeft(), origin = npc })
        end

        member:messageSpecial(ID.text.GRAFT_OFFSET + graft - 1)
    end

    instance:spawnGroup(data.places[data.round])
end

function content:onGroupDefeated(instance, group)
    local data = instance:getData()
    data.isUp = false

    if data.round == #rounds then
        instance:complete()
    end
end

-- She follows whoever asked first.
function content:onTick(instance, elapsed)
    local leaderId = instance:getData().leader
    local leader   = leaderId and GetPlayerByID(leaderId)
    if leader and leader:getInstance() then
        self:walkAfter(self:findAll(instance, 'Nareema')[1], leader, 4)
    end
end

return content
