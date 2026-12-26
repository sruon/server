-----------------------------------
-- Meeble Burrows: Sauromugue Champaign, Assistant
-- !instance 129 assistant_sauromugue
-- https://www.bg-wiki.com/ffxi/Category:Meeble_Burrows_(Sauromugue)
-- TODO: Mining the worms of the fourth expedition with a pickaxe
-----------------------------------
local text = require('scripts/globals/instance/kinds/meeble/text')
-----------------------------------
local content = InstanceMeeble:new()

content.steps =
{
    {
        name   = 'expedition_1',
        warp   = 'expedition_1',
        opens  = { '_3l4', '_3l5' },
        goal   = 'VANQUISH',
        text   = 'VANQUISH_ALL',
        counts = { 2, 5, 7 },
        marks  = { 800, 1700, 2400 },
    },
    {
        name  = 'expedition_2',
        warp  = 'expedition_2',
        opens = { '_llb', '_lld' },
        goal  = 'ARRIVE',
        text  = 'ARRIVE',
        quiet = true,
        marks = { 400, 850, 2400 },
    },
    {
        name         = 'expedition_3',
        warp         = 'expedition_3',
        hasStrongbox = true,
        goal         = 'VANQUISH',
        text         = 'VANQUISH_SOME',
        spare        = 'Snarling_Meeble',
        counts       = { 5, 15, 28 },
        marks        = { 800, 1700, 2400 },
    },
    {
        name         = 'expedition_4',
        warp         = 'expedition_4',
        hasStrongbox = true,
        goal         = 'FEED',
        text         = 'FEED',
        npc          = 'Ollek',
        item         = xi.item.BURROW_WORM,
        counts       = { 5, 10, 15 },
        marks        = { 800, 1700, 2400 },
    },
    {
        name    = 'expedition_5',
        warp    = 'expedition_5',
        goal    = 'BOSS',
        text    = 'BOSS',
        keyItem = xi.keyItem.MOSS_COVERED_SHARD,
        marks   = 1000,
    },
}

-- BG Wiki has about a third for the first.
local wormChance = { Ore_Cruncher = 33, Ore_Devourer = 100 }

local function giveWorm(player)
    if player:addTempItem(xi.item.BURROW_WORM) then
        player:messageSpecial(text.TEMP_ITEM_OBTAINED, xi.item.BURROW_WORM)
        return true
    end

    player:messageSpecial(text.TEMP_ITEM_HELD, xi.item.BURROW_WORM)

    return false
end

function content:onMobDefeated(instance, mob)
    local chance = wormChance[mob:getName()]
    if not chance or math.randomInt(1, 100) > chance then
        return
    end

    local nearest
    for _, player in pairs(instance:getChars()) do
        if not nearest or player:checkDistance(mob) < nearest:checkDistance(mob) then
            nearest = player
        end
    end

    if nearest then
        giveWorm(nearest)
    end
end

-- Each ??? has one.
function content:onTrigger(player, npc)
    if
        self:getStep(npc:getInstance()).goal == 'FEED' and
        string.find(npc:getName(), '^qm%d$') and
        giveWorm(player)
    then
        npc:setStatus(xi.status.DISAPPEAR)
    end
end

return content
