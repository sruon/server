-----------------------------------
-- Area: RaKaznar_Inner_Court
-----------------------------------
zones = zones or {}

zones[xi.zone.RAKAZNAR_INNER_COURT] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        NOTHING_OUT_OF_ORDINARY       = 6409, -- There is nothing out of the ordinary here.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        HOMEPOINT_SET                 = 7707, -- Home point set!
        CANNOT_ENTER                  = 7737, -- This area is fully occupied. You are unable to enter.
        MEMBER_NO_REQS                = 7742, -- Not all of your party members meet the requirements for this objective. Unable to enter area.
    },
    mob =
    {
        REIVE_MOB_OFFSET = GetFirstID('Heliotrope_Barrier'),
    },
    npc =
    {
        REIVE_COLLISION_OFFSET = GetFirstID('_7o0'),
    },
}

return zones[xi.zone.RAKAZNAR_INNER_COURT]
