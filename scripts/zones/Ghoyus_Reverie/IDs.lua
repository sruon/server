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
        FORCED_INTO_FLIGHT            = 7320, -- Nhev and Syu have been forced into flight more than <number> times...

        NHEV =
        {
            FOLLOWS  = 7302, -- As you lead, we shall follow. Let us make for Windurst, frrriend.
            WAITS    = 7304, -- Searrrching for a detour, are you? I'll wait here, but don't be long.
            AFRAID   = 7306, -- Watch out! Those shifty Goblins are just itching to rrrat me out to my pursuers. I'll wait here until the path is clear!
            FLEES    = 7307, -- Grrr...! I can't allow myself to be seen by those filthy crrrows! Cover me, friend!
            IS_THERE = 7309, -- Ahh, I can smell the lush foliage of the capital. It would seem we've rrreached our destination.
        },

        SYU =
        {
            FOLLOWS  = 7311, -- Meowmmy said there's lots of yummy things in Windurst! I wanna go now!
            WAITS    = 7313, -- You want me to wait here? Okaaay. But don't go far. It's dark and scarrry here...
            AFRAID   = 7315, -- Meoooooowww... Make the scarrry Goblin go away, [mister/lady]!
            FLEES    = 7316, -- Waaaaaaaaahhh! What's that thing!? It's creepy and crawly and pinchy and--Meowmmy, help!
            IS_THERE = 7318, -- We're here already? Thanks, [mister/lady]! Yummy mithkabobs, here I come!
        },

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
        NHEV_BEFRATHI = GetFirstID('Nhev_Befrathi'),
        SYU_BEFRATHI  = GetFirstID('Syu_Befrathi'),
    },
}

return zones[xi.zone.GHOYUS_REVERIE]
