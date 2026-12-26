-----------------------------------
-- Area: Ghoyus_Reverie
-----------------------------------
zones = zones or {}

zones[xi.zone.GHOYUS_REVERIE] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        KEYITEM_LOST                  = 6399, -- Lost key item: <keyitem>.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        TIME_TO_COMPLETE              = 7069, -- You have <number> [minute/minutes] (Earth time) to complete your objectives.
        TIME_REMAINING_MINUTES        = 7070, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7071, -- Time remaining: <number> [second/seconds] (Earth time).
        PARTY_FALLEN                  = 7072, -- All party members have fallen in battle. Exiting in <number> [minute/minutes].
        EXCENMILLE_FALLEN             = 7300, -- Excenmille has fallen.
        ALL_HOSTILES_CLEARED          = 7338, -- Operation successful! The caverns have been cleared of all hostiles. You should report back to Pesoso immediately.
        DETONATIN_CHARGE              = 7343, -- Detonatin' explosive charge! Keep those legs pumpin', soldier!
        YOUVE_FAILED_US               = 7345, -- You've failed us, soldier. Let everybody down. It's back to the captain with you!
        MISSION_COMMENCED             = 7346, -- Mission commenced!
        CHARGES_REMAINING             = 7347, -- Explosive charges remaining: <number>.
        ALL_OPERATIVES_LEFT           = 7348, -- All operatives have evacuated. Report back to the captain!
        MISSION_FAILED_REPORT         = 7349, -- Mission failed. Report back to the captain without delay!
    },
    mob =
    {
        DOOMVOID_NM  = GetFirstID('Serket'),
        LAMBTON_WORM = GetFirstID('Lambton_Worm'),
    },
    npc =
    {
    },
}

return zones[xi.zone.GHOYUS_REVERIE]
