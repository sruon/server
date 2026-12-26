-----------------------------------
-- Area: Walk of Echoes [P1]
-----------------------------------
zones = zones or {}

zones[xi.zone.WALK_OF_ECHOES_P1] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_LOST                  = 6399, -- Lost key item: <keyitem>.
        YOU_OBTAIN_ITEM               = 6401, -- You obtain <number> <item>!
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        NOT_ENOUGH_IZZAT              = 7238, -- You don't have enough izzat.
        IZZAT_RECEIVED                = 7239, -- You receive <number> izzat, for a total of <number>.
    },
    mob =
    {
        LADY_LILITH    = GetFirstID('Lady_Lilith'),
        SUMMONED_GYVES = { GetFirstID('Lady_Lilith') + 4, GetFirstID('Lady_Lilith') + 5 },
        RING_GYVES     = { GetFirstID('Lady_Lilith') + 13, GetFirstID('Lady_Lilith') + 17, GetFirstID('Lady_Lilith') + 21, GetFirstID('Lady_Lilith') + 25 },
    },
    npc =
    {
        CHEST_OFFSET             = GetFirstID('Chest', 'odyssey_sheol_a_p1'),
        ETHEREAL_JUNCTION_OFFSET = GetFirstID('Ethereal_Junction', 'odyssey_sheol_a_p1'),
    },
}

return zones[xi.zone.WALK_OF_ECHOES_P1]
