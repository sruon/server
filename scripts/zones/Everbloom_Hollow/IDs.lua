-----------------------------------
-- Area: Everbloom_Hollow
-----------------------------------
zones = zones or {}

zones[xi.zone.EVERBLOOM_HOLLOW] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        TIME_TO_COMPLETE              = 7170, -- You have <number> [minute/minutes] (Earth time) to complete your objectives.
        TIME_REMAINING_MINUTES        = 7171, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7172, -- Time remaining: <number> [second/seconds] (Earth time).
        PARTY_FALLEN                  = 7173, -- All party members have fallen in battle. Exiting in <number> [minute/minutes].
        SOLDIER_UNFOCUSED             = 7336, -- The soldier seems unfocused...
        SOLDIER_TRAINS_HARDER         = 7337, -- The soldier has begun training harder!
        SOLDIER_HAS_VIGOR             = 7338, -- The soldier is fighting with vigor!
        TRAINING_SUCCESS              = 7339, -- The soldier seems better conditioned! The training session was a success!
        TRAINING_FAILURE              = 7340, -- This training session has ended in failure...
        OPERATION_COMPLETE            = 7341, -- Operation complete.
        OPERATION_FAILED              = 7342, -- Unable to complete operation.
        NOW_YOU_FIGHT_ME              = 7388, -- You fight well. You defeat my underlings. But now you fight me!
        ATTACHED_TO_FUSE              = 7406, -- % is attached to the [red/green/blue] fuse.
        SWITCH_NO_RESPONSE            = 7407, -- A [red/green/blue] fuse extends from what appears to be an ignition switch. There is no response.
        THUNDEROUS_EXPLOSION          = 7410, -- A thunderous explosion sounds in the distance.
        SWITCH_ALREADY_USED           = 7411, -- The ignition switch for the [red/green/blue] fuse has already been activated.
        TEMPORARY_ITEM                = 7420, -- Obtained temporary item: %!
        CANNOT_CARRY_MORE             = 7421, -- You cannot carry any more %.
        HAVE_RUN_OUT                  = 7423, -- You have run out of %.
        GO_FORTH_STONE_LEGION         = 7435, -- Go forth, Fangmonger Stone Legion, and lay waste to those who would defy my will!
        BOSTILLETTE_REPORTING         = 7444, -- Engineer Bostillette reporting for duty!
    },
    mob =
    {
        DOOMVOID_NM        = GetFirstID('King_Arthro'),
        LAMBTON_WORM       = GetFirstID('Lambton_Worm'),
        KNIGHT_CRAB_OFFSET = GetFirstID('Knight_Crab'),
        MEEBLE_KRAKEN      = GetFirstID('Cave_Kraken', 'meeble_s_researcher'),
    },
    npc =
    {
        LEFTOVERS     = GetFirstID('qm2'),
        SWITCH_OFFSET = GetFirstID('Switch'),
        MAZE_EXIT     = GetFirstID('qm30') + 1,
    },
}

return zones[xi.zone.EVERBLOOM_HOLLOW]
