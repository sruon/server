-----------------------------------
-- Area: Periqia
-----------------------------------
zones = zones or {}

zones[xi.zone.PERIQIA] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        FULL_INVENTORY_AFTER_TRADE    = 6391, -- You cannot obtain the <item>. Try trading again after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        KEYITEM_LOST                  = 6399, -- Lost key item: <keyitem>.
        NOT_HAVE_ENOUGH_GIL           = 6400, -- You do not have enough gil.
        ITEMS_OBTAINED                = 6404, -- You obtain <number> <item>!
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        TEMP_ITEM                     = 7331, -- Obtained temporary item: <item>!
        PLAYER_OBTAINS_ITEM           = 7332, -- <name> obtains <item>!
        ASSAULT_START_OFFSET          = 7467, -- Max MP Down removed for <name>.
        TIME_TO_COMPLETE              = 7528, -- You have <number> [minute/minutes] (Earth time) to complete this mission.
        MISSION_FAILED                = 7529, -- The mission has failed. Leaving area.
        RUNE_UNLOCKED_POS             = 7530, -- Mission objective completed. Unlocking Rune of Release ([A/B/C/D/E/F/G/H/I/J/K/L/M/N/O/P/Q/R/S/T/U/V/W/X/Y/Z]-<number>).
        RUNE_UNLOCKED                 = 7531, -- Mission objective completed. Unlocking Rune of Release.
        ASSAULT_POINTS_OBTAINED       = 7532, -- You gain <number> [Assault point/Assault points]!
        TIME_REMAINING_MINUTES        = 7533, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7534, -- Time remaining: <number> [second/seconds] (Earth time).
        FADES_INTO_NOTHINGNESS        = 7535, -- The <keyitem> fades into nothingness...
        PARTY_FALLEN                  = 7536, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        EXCALIACE_MESSAGE_OFFSET      = 7545, -- Such a lot of trouble for one little corsair... Shall we be on our way?
        RYAAF_OFFSET                  = 7563, -- Y-you're not a zombie...? You came all the way in here to find me...?
        RHAGMAKAH_OFFSET              = 7568, -- My thanks!
        BALARAHB_OFFSET               = 7572, -- I thank you for saving me. My name is Balarahb. It wouldn't have been long before a draugar or a qutrub dragge
        LAMIA_LOOKS                   = 7576, -- You think the monster may have looked this way!
        LAMIA_FINDS                   = 7577, -- You've been found!
        SWITCH_OFFSET                 = 7585, -- You lift the switch on the bridge mechanism.
        MINE_DETECTOR_OFFSET          = 7591, -- The mine detector lost its signal...
        MINE_OFFSET                   = 7597, -- A Qiqirn mine's time-based fuse seems to have been activated somewhere...
        DOOR_OFFSET                   = 7600, -- The door is locked...
        UMARID_OFFSET                 = 7603, -- Uhhhg... Must...kill...
        LAMIA_17_OFFSET               = 7607, -- What do we have here? What gives you the right to come into my lair and steal my pets?
        BLADES_CLASH                  = 7609, -- You hear the sound of blades clashing in the distance.
        KARAZAHM_FALLS                = 7614, -- Glory...to the...Empire...
        KARAZAHM_OFFSET               = 7615, -- You! Mercenary! Lend me your hand!
        MERROW_16                     = 7617, -- And the little merrow said, What plump arms you have! And the little merrow said, What juicy legs you have!
        MAYMUN_OFFSET                 = 7619, -- Battle automaton Mark-II, Maymun. Awaiting command.
        MARK_II_COUNT                 = 7668, -- You have retrieved <number> Mark-II[/s] so far.
        GOLDEMAR_OFFSET               = 7671, -- Come traveller. Gaze upon my wonderous selection of wicked wares. And remember, you break it, you bought it!
    },

    mob =
    {
        EXCALIACE             = GetFirstID('Excaliace'),
        K23H1_LAMIA           = GetFirstID('K23H1-LAMIA'),
        PUTRID_IMMORTAL_GUARD = GetFirstID('Putrid_Immortal_Guard'),
    },

    npc =
    {
        ANCIENT_LOCKBOX = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE = GetFirstID('Rune_of_Release'),
    }
}

return zones[xi.zone.PERIQIA]
