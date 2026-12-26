-----------------------------------
-- Area: Lebros_Cavern
-----------------------------------
zones = zones or {}

zones[xi.zone.LEBROS_CAVERN] =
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
        MINE_COUNTDOWN                = 6987, -- <number>...
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        TEMP_ITEM                     = 7230, -- Obtained temporary item: <item>!
        PLAYER_OBTAINS_ITEM           = 7231, -- <name> obtains <item>!
        ASSAULT_START_OFFSET          = 7366, -- Max MP Down removed for <name>.
        TIME_TO_COMPLETE              = 7427, -- You have <number> [minute/minutes] (Earth time) to complete this mission.
        MISSION_FAILED                = 7428, -- The mission has failed. Leaving area.
        RUNE_UNLOCKED_POS             = 7429, -- Mission objective completed. Unlocking Rune of Release ([A/B/C/D/E/F/G/H/I/J/K/L/M/N/O/P/Q/R/S/T/U/V/W/X/Y/Z]-<number>).
        RUNE_UNLOCKED                 = 7430, -- Mission objective completed. Unlocking Rune of Release.
        ASSAULT_POINTS_OBTAINED       = 7431, -- You gain <number> [Assault point/Assault points]!
        TIME_REMAINING_MINUTES        = 7432, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7433, -- Time remaining: <number> [second/seconds] (Earth time).
        PARTY_FALLEN                  = 7435, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        STORMER_OFFSET                = 7444, -- Thank Zahak you're here. I was about to start eating my boots!
        YAZUHMA_OFFSET                = 7448, -- Why don't you deliver the rations I already gave you?
        SWITCH_OFFSET                 = 7456, -- A switch lights up on the device... It is flickering faintly...
        BORGERLUR                     = 7460, -- Uggghhh... H-how did you know...? Borgerlur, lost in own clever plan...
        APKALLU_OFFSET                = 7463, -- You cannot take this apkallu with you.
        APKALLU_CRY_OFFSET            = 7471, -- Squee squee squee, quark squee quark, quark squee quark quark!
        MATCHMAKER_OFFSET             = 7487, -- The slightly smaller ones are the girrrls, and the bigger ones are the guys. Let's see how many couples you ca
        EGGS_OFFSET                   = 7492, -- This place is crrrawling with slimy eggnappers, and it's your job to make 'em scrrramble!
        WHYJHAM_OFFSET                = 7501, -- Finally! I was beginning to think that the Empire sought to abandon us here.
        KADJAYA_ATTACKED              = 7503, -- Take your hands off me! Do you know who I am!?
        GUARD_FALLS                   = 7505, -- Protect...the...Pearl...
        GUARD_WARNS                   = 7508, -- Look out! The enemy's approaching from this side!
        KADJAYA_OFFSET                = 7511, -- What are you waiting for? Slay the barbarians at once!
    },

    mob =
    {
        BRITTLE_ROCK   = GetFirstID('Brittle_Rock'),
        FEMALE_APKALLU = GetFirstID('Lebros_Apkallu') + 8,
        VOLCANIC_BOMB  = GetFirstID('Volcanic_Bomb'),
    },

    npc =
    {
        ANCIENT_LOCKBOX = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE = GetFirstID('Rune_of_Release'),
        LEBROS_APKALLU  = GetTableOfIDs('Lebros_Apkallu')[17], -- After the sixteen mobs of Egg Conservation.
        _1rx            = GetFirstID('_1rx'),
        _1ry            = GetFirstID('_1ry'),
        _1rz            = GetFirstID('_1rz'),
        _jr0            = GetFirstID('_jr0'),
        _jr1            = GetFirstID('_jr1'),
    }
}

return zones[xi.zone.LEBROS_CAVERN]
