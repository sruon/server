-----------------------------------
-- Meeble Burrows: Sauromugue Champaign, Associate Researcher
-- !instance 93 associate_researcher_sauromugue
-- https://www.bg-wiki.com/ffxi/Category:Meeble_Burrows_(Sauromugue)
-- TODO: Expeditions 3 to 5. Nobody recorded them.
-----------------------------------
local content = InstanceMeeble:new()

content.steps =
{
    {
        name         = 'expedition_1',
        warp         = 'expedition_1',
        hasStrongbox = true,
        opens        = { '_2l5', '_2l6', '_2le' },
        goal         = 'VANQUISH',
        text         = 'VANQUISH_ALL',
        counts       = { 8, 12, 18 },
        marks        = { 900, 2000, 3000 },
    },
    {
        name         = 'expedition_2',
        warp         = 'expedition_2',
        hasStrongbox = true,
        opens        = '_2l2',
        goal         = 'POINTS',
        text         = 'POINTS',
        noKO         = true,
        marks        = { 800, 1700, 2400 },
    },
}

return content
