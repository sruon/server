-----------------------------------
-- Area: Maquette_Abdhaljs-Legion_B (287)
-----------------------------------
zones = zones or {}

zones[xi.zone.MAQUETTE_ABDHALJS_LEGION_B] =
{
    text =
    {
        KEYITEM_LOST                  = 6399, -- Lost key item: <keyitem>.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        HALLMARKS_RECEIVED            = 7105, -- You receive <number> hallmark[/s] and now have <number>. Your running total of hallmarks is <number>.
        GALLANTRY_RECEIVED            = 7106, -- You receive <number> badge[/s] of gallantry and now have <number>. Your running total of badges of gallantry is <number>.
        WISDOM_FLOWS                  = 7307, -- The sage's wisdom flows through you.
        PROWESS_FLOWS                 = 7308, -- The warrior's prowess flows through you.
        BONUS_HALLMARKS               = 7309, -- You receive a bonus <number> hallmark[/s]!
    },
    mob =
    {
        17952867,
    },
    npc =
    {
    },
}

return zones[xi.zone.MAQUETTE_ABDHALJS_LEGION_B]
