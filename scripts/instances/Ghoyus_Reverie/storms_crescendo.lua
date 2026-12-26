-----------------------------------
-- Mission: Storm's Crescendo
-- https://ffxiclopedia.fandom.com/wiki/Storm%27s_Crescendo
--
-- Antje has everyone run to 24 operatives. Each keeps them running. Who talks to one without that has to start over.
-- TODO: How long each makes them run for
-----------------------------------
local ID = zones[xi.zone.GHOYUS_REVERIE]
-----------------------------------
local content = InstanceCrystalWar:new()

content.mission       = xi.mission.id.wotg.STORMS_CRESCENDO
content.var           = 'Status'
content.before        = 1
content.after         = 2
content.isKeyTomorrow = true

content.steps =
{
    { name = 'operatives', groups = {}, exits = {} },
}

local event =
{
    BRIEFING = 10,
    REPORT   = 12,
}

local operatives   = set{ '2nd_Legion_Scout', '7th_Cohors_Engineer' }
local charges      = 24
local fleeDuration = 30 -- Capture needed (they were 3 to 12 seconds apart)

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.done  = {}
    data.count = 0
end

local function startOver(instance)
    local data = instance:getData()
    data.done  = {}
    data.count = 0

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.MISSION_FAILED_REPORT)
        player:delStatusEffect(xi.effect.FLEE)
        player:setPos(instance:getWarp('antje'))
    end
end

function content:onTrigger(player, npc)
    local instance = player:getInstance()
    local data     = instance:getData()

    if npc:getName() == 'Antje' then
        player:startEvent(data.count == charges and event.REPORT or event.BRIEFING, 12)
    elseif
        operatives[npc:getName()] and
        not data.done[npc:getID()]
    then
        if not player:hasStatusEffect(xi.effect.FLEE) then
            player:showText(npc, ID.text.YOUVE_FAILED_US)
            startOver(instance)
            return
        end

        data.done[npc:getID()] = true
        data.count = data.count + 1
        player:showText(npc, ID.text.DETONATIN_CHARGE)
        player:addStatusEffect(xi.effect.FLEE, { power = 10000, duration = fleeDuration, origin = player })

        for _, member in pairs(instance:getChars()) do
            if data.count == charges then
                member:messageSpecial(ID.text.ALL_OPERATIVES_LEFT)
            else
                member:messageSpecial(ID.text.CHARGES_REMAINING, charges - data.count)
            end
        end
    end
end

function content:onEventUpdate(player, csid, option, npc)
    if csid == event.BRIEFING then
        return self:warpTo(player, 'antje')
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    if csid == event.BRIEFING and option == 1 then
        player:addStatusEffect(xi.effect.FLEE, { power = 10000, duration = fleeDuration, origin = player })
        player:messageSpecial(ID.text.MISSION_COMMENCED)
    elseif csid == event.REPORT and instance:getData().count == charges then
        instance:complete()
    end
end

return content
