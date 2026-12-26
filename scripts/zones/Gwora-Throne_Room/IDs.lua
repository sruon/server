-----------------------------------
-- Area: Gwora-Throne_Room (299)
-----------------------------------
zones = zones or {}

zones[xi.zone.GWORA_THRONE_ROOM] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        KEYITEM_LOST                  = 6399, -- Lost key item: <keyitem>.
        NOTHING_OUT_OF_ORDINARY       = 6409, -- There is nothing out of the ordinary here.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        CONQUEST_BASE                 = 7069, -- Tallying conquest results...
        PARTY_FALLEN                  = 7230, -- All party members have been knocked out. Leaving the instance in <number> [minute/minutes].
        CALL_UPON_THE_SOULS           = 7235, -- I call upon the souls of Dazbog, Magh Bihu, and Gloom Phantom... Come forth to do my bidding!
        DESTROYER_FALLS               = 7236, -- Ungh! I leave...the rest to you... (the others follow)
        HELPER_JOINS                  = 7239, -- Remember! Not just any weapon can defeat Chaos! (the others follow, all but Medada have one)
        HELPER_STEPS_IN               = 7245, -- <player>! You must never give up! (the others follow)
        IN_THE_NAME_OF_CHAOS          = 7252, -- The heavens and earth, as well as the order of the natural universe... All shall come undone in the name of Chaos.
        HELPER_FALLS                  = 7253, -- This might be the end... (the others follow)
    },
    mob =
    {
        CHAOS                     = GetFirstID('Chaos'),
        HELPER_OFFSET             = GetFirstID('Gurebu-Ogurebu'),
        GARAZU_HOREIZU            = GetFirstID('Garazu-Horeizu'),
        DESTINY_DESTROYERS_OFFSET = GetFirstID('Paragons_Gloam') + 1,
    },
    npc =
    {
    },
}

return zones[xi.zone.GWORA_THRONE_ROOM]
