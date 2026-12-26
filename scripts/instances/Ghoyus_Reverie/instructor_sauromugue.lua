-----------------------------------
-- Meeble Burrows: Sauromugue Champaign, Instructor
-- !instance 129 instructor_sauromugue
-- https://www.bg-wiki.com/ffxi/Category:Meeble_Burrows_(Sauromugue)
-- TODO: The first is a maze, whose walls are not the same each time. These are the ones of the capture.
-----------------------------------
local content = InstanceMeeble:new()

content.steps =
{
    {
        name    = 'expedition_1',
        warp    = 'expedition_1',
        opens   = { '_3l2', '_3l3', '_3l6', '_3l7', '_3l9', '_3lb', '_3le', '_3lh', '_3li', '_3lj', '_3lk' },
        goal    = 'ARRIVE',
        text    = 'ARRIVE_IN_TIME',
        minutes = { 15, 10, 5 },
        marks   = { 800, 1400, 2000 },
    },
    {
        name         = 'expedition_2',
        warp         = 'expedition_2',
        hasStrongbox = true,
        goal         = 'ALTERNATE',
        text         = 'ALTERNATE',
        counts       = { 8, 16, 24 },
        marks        = { 850, 2000, 3000 },
    },
    {
        name         = 'expedition_3',
        warp         = 'expedition_3',
        hasStrongbox = true,
        groups       = {},
        exits        = {},
        goal         = 'SURVIVE',
        text         = 'SURVIVE',
        counts       = { 5, 8, 12 },
        noKO         = true,
        marks        = { 850, 2000, 3000 },
    },
    {
        name         = 'expedition_4',
        warp         = 'expedition_4',
        hasStrongbox = true,
        opens        = '_3ly',
        goal         = 'VANQUISH',
        text         = 'VANQUISH_ALL',
        counts       = { 5, 10, 14 },
        marks        = { 850, 1850, 2700 },
    },
    {
        name    = 'expedition_5',
        warp    = 'expedition_5',
        goal    = 'BOSS',
        text    = 'BOSS',
        keyItem = xi.keyItem.ESSENCE_OF_PERFERVIDITY,
        marks   = 1200,
    },
}

-- Seconds. The first six are from the capture. Capture needed for the others.
local waves = { 15, 90, 180, 270, 330, 390, 450, 510, 570, 630 }

-- They come up in the tunnels on both sides and run for the players.
function content:onTick(instance, elapsed)
    if self:getStep(instance).goal ~= 'SURVIVE' then
        return
    end

    for wave, seconds in ipairs(waves) do
        if elapsed == seconds then
            for _, mobId in ipairs(instance:spawnGroup(string.format('wave_%d', wave))) do
                local mob    = GetMobByID(mobId, instance)
                local player = self:findNearestFoe(instance, mob)
                if player then
                    mob:updateEnmity(player)
                end
            end
        end
    end
end

return content
