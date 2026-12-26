-----------------------------------
-- Meeble Burrows: Sauromugue Champaign, Researcher
-- !instance 86 researcher_sauromugue
-- https://www.bg-wiki.com/ffxi/Category:Meeble_Burrows_(Sauromugue)
-- TODO: Expeditions 3 to 5. Nobody recorded them.
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
local content = InstanceMeeble:new()

content.steps =
{
    {
        name         = 'expedition_1',
        warp         = 'expedition_1',
        hasStrongbox = true,
        goal         = 'VANQUISH',
        text         = 'VANQUISH_COUNTED',
        counts       = { 10, 15, 18 },
        marks        = { 900, 2000, 3000 },
    },
    {
        name         = 'expedition_2',
        warp         = 'expedition_2',
        hasStrongbox = true,
        opens        = { '_2e8', '_2e9' },
        goal         = 'PAIRS',
        text         = 'PAIRS',
        counts       = { 8, 16, 24 },
        within       = 3,
        marks        = { 900, 2000, 3000 },
    },
}

-- BG Wiki: the kraken in the lake never bit in the first five minutes. Only works with FISHING_ENABLE in settings/map.lua.
local bitesAfter = 300
local lakeRange  = 30

function content:onFishingCheck(player, areaId)
    local instance = player:getInstance()
    if
        self:getStep(instance).name == 'expedition_1' and
        instance:getTimeLimit() - instance:getTimeLeft() >= bitesAfter and
        player:checkDistance(self:findAll(instance, 'qm1')[1]) < lakeRange
    then
        return { ID.mob.MEEBLE_KRAKEN }
    end
end

return content
