-----------------------------------
-- Meeble Burrows: Sauromugue Champaign, Adjunct
-- !instance 129 adjunct_sauromugue
-- https://www.bg-wiki.com/ffxi/Category:Meeble_Burrows_(Sauromugue)
-----------------------------------
local content = InstanceMeeble:new()

content.steps =
{
    {
        name         = 'expedition_1',
        warp         = 'expedition_1',
        hasStrongbox = true,
        opens        = '_3lm',
        goal         = 'VANQUISH',
        text         = 'VANQUISH_ALL',
        counts       = { 10, 20, 22 },
        marks        = { 700, 1500, 2000 },
    },
    {
        name  = 'expedition_2',
        warp  = 'expedition_2',
        opens = '_ll2',
        goal  = 'VANQUISH_KINDS',
        text  = 'VANQUISH_EFTS',
        kinds = { { 'Pugnacious_Eft' }, { 'Pugnacious_Eft', 'Feeble_Eft' }, { 'Pugnacious_Eft', 'Feeble_Eft', 'Bellicose_Tarichuk' } },
        marks = { 700, 1500, 2000 },
    },
    {
        name    = 'expedition_3',
        warp    = 'expedition_3',
        goal    = 'EXAMINE',
        text    = 'EXAMINE',
        targets = 4,
        counts  = { 2, 3, 4 },
        quiet   = true,
        marks   = { 700, 1500, 2000 },
    },
    {
        name         = 'expedition_4',
        warp         = 'expedition_4',
        hasStrongbox = true,
        goal         = 'VANQUISH',
        text         = 'EXTINGUISH',
        message      = 'SAFEPOINT_EXTINGUISHED',
        only         = 'Subterranean_Safepoint',
        counts       = { 1, 2, 3 },
        marks        = { 700, 1500, 2000 },
    },
    {
        name    = 'expedition_5',
        warp    = 'expedition_5',
        goal    = 'BOSS',
        text    = 'BOSS',
        keyItem = xi.keyItem.GOLDEN_WING,
        marks   = 1000,
    },
}

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Subterranean_Safepoint' then
        mob:setAutoAttackEnabled(false)
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setMobMod(xi.mobMod.NO_AGGRO, 1)
        mob:setMobMod(xi.mobMod.NO_LINK, 1)
    end
end

-- More of them come when the first is out.
function content:onMobDefeated(instance, mob)
    local data = instance:getData()
    if mob:getName() == 'Subterranean_Safepoint' and not data.hasMore then
        data.hasMore = true
        instance:spawnGroup('reinforcements')
    end
end

return content
