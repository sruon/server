-----------------------------------
-- Area: Reisenjima
-----------------------------------
zones = zones or {}

zones[xi.zone.REISENJIMA] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        ITEMS_OBTAINED                = 6404, -- You obtain <number> <item>!
        NOTHING_OUT_OF_ORDINARY       = 6409, -- There is nothing out of the ordinary here.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        YOU_HAVE_USED                 = 7623, -- You have used <item>.
        MEMBER_NO_REQS                = 8076, -- Not all of your party members meet the prerequisites for this objective.
        AREA_FULL                     = 8078, -- The area is currently full. Please try again later.
        APPLIED_TO_ENTER              = 8080, -- You have applied to enter <destination>.
        WAIT_FOR_BATTLEFIELD          = 8081, -- Please wait in <area> while the battle is being prepared. Your registration number is <number>.
        BATTLE_COMMENCES              = 8082, -- The battle commences! Enter via the earthly concrescence by <time>.
        INSTANCE_BEING_SET_UP         = 8087, -- The battlefield is currently being set up.
        AUTO_TRANSPORT                = 8100, -- Auto-transport has been [disabled/enabled].
    },
    mob =
    {
    },
    npc =
    {
    },
}

return zones[xi.zone.REISENJIMA]
