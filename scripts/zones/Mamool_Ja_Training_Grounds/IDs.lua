-----------------------------------
-- Area: Mamool_Ja_Training_Grounds
-----------------------------------
zones = zones or {}

zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS] =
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
        PARTY_FALLEN                  = 7536, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        BRUJEEL_TEXT                  = 7545, -- Am I glad to see you!
        SAGELORD_OFFSET               = 7551, -- <Cough, cough>... Pay for...insulting the Sagelord...you shall...
        VISCOUS_LIQUID_OFFSET         = 7555, -- There is a curious liquid here.
        QUHAAJA_OFFSET                = 7561, -- The time for this mission is limited. Get as many supplies as you can from those lizard bastards before time r
        TRAINER_WARPED                = 7565, -- You seem to have been brought here by some strange magic...
        SUPPLIES_MISSING              = 7566, -- The supplies you seized are missing!
        TRAINER_SPOTS                 = 7567, -- Scaleless heathen... A taste of my wrath, you shall have!
        SPY_OFFSET                    = 7568, -- Yooo loook for double agent spy Qiqirn? Just <number> [yalm/yalms] over there, okay?
        SPY_SHOCKED                   = 7592, -- Have nooo secret infooo, so very sad. Maybe cry, okay?
        SPY_CAUGHT                    = 7593, -- ...How yooo know that?
        SPY_INNOCENT                  = 7594, -- Have nooo secret infooo. Hm hm hm... sooo shock, no?
        ZAHAKAHM_OFFSET               = 7602, -- Listen up! The enemy has stolen multiple gems from the Empress's royal treasury! The treasure has been sighted
        CARRIER_OFFSET                = 7608, -- You have been transported here by some mysterious force...
        BADGE_OFFSET                  = 7610, -- Ahahaha! Mine, the treasure is!!!
        FOUND_TEMP_ITEM               = 7616, -- Obtained temporary item: <item>!
        GEM_OFFSET                    = 7618, -- Some strange force is preventing you from taking the treasure out of the box.
        LUMAAYU_OFFSET                = 7627, -- I'm Lumaayu of the Black Leopards. If you hadn't saved me, I'd be in the jaws of some vicious Mamool Ja monste
        GATE_IS_LOCKED                = 7645, -- The gate is locked. Maybe you could open it if you had temporary item: <item>.
        HORDE_OFFSET                  = 7646, -- The first wave of enemy forces is advancing...
        ZIMAHD_OFFSET                 = 7651, -- Ah... You're one of the mercenaries, come to capture the marids. Here, take this special tranquilizer dart.
        DART_OFFSET                   = 7655, -- ......
        GARJHAM_OFFSET                = 7659, -- Ah, we've been waiting for you, Subject...K-7.
        OROCHI_OFFSET                 = 7672, -- Orochi has begun to thrash its tail about.
    },

    mob =
    {
        DILAPIDATED_GATE     = GetFirstID('Dilapidated_Gate'),
        MAMOOL_JA_WARDER_WHM = GetFirstID('Mamool_Ja_Warder_whm'),

    },

    npc =
    {
        ANCIENT_LOCKBOX = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE = GetFirstID('Rune_of_Release'),
        BRUJEEL         = GetFirstID('Brujeel'),
        QIQIRN_SPY      = GetFirstID('Qiqirn_Spy'),
        SUPPLIES_CRATE  = GetFirstID('Supplies_Crate'),
        _JU3            = GetFirstID('_ju3'),
        _JU5            = GetFirstID('_ju5'),
        _JU7            = GetFirstID('_ju7'),
        _JUL            = GetFirstID('_jul'),
        _JUM            = GetFirstID('_jum'),
        _JUN            = GetFirstID('_jun'),
    },
}

return zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
