-----------------------------------
-- Area: Leujaoam_Sanctum
-----------------------------------
zones = zones or {}

zones[xi.zone.LEUJAOAM_SANCTUM] =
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
        PARTY_FALLEN                  = 7536, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        FIND_NOTHING                  = 7545, -- You find nothing.
        FINDS_ITEM                    = 7546, -- <player> finds <item>!
        OBTAINS_TEMP_ITEM             = 7547, -- <player> obtains the temporary item: <item>!
        TEMP_ITEM_BREAKS              = 7548, -- Your <item> (temporary item) breaks!
        MINING_IS_POSSIBLE_HERE       = 7549, -- Mining is possible here if you have <item> (temporary item).
        MOVE_CLOSER                   = 7550, -- You must move closer to the target.
        CANNOT_MINE_NOW               = 7551, -- You can't mine here right now...
        MULWAHAH_OFFSET               = 7553, -- You found some? Let's take a look then...
        CHANOIX_OFFSET                = 7560, -- Oh dear... There was no such branching of passages on the map I was given...
        GRASS_OFFSET                  = 7579, -- There is some shanarha grass growing here. It is still untouched.
        HARVESTING_IS_POSSIBLE_HERE   = 7583, -- You might be able to harvest here if you had temporary item: <item>.
        SICKLE_BREAKS                 = 7584, -- Your <item> breaks! You can no longer use it to harvest here...
        HARVEST_NOTHING               = 7585, -- You were unable to harvest anything...
        SHEPHERD_OFFSET               = 7587, -- If yooo want big karakul sheeeep, yooo give either 1 <item>, 4 <item>, or 2 of 10 <item>, okay?
        EXCHANGE_OFFSET               = 7601, -- Yooo want <item>? But already have one, yooo know? Yooo greedy.
        SUPPLIES_FOUND                = 7629, -- Obtained temporary item: <item>!
        IMMORTALS_HAVE_SUPPLIES       = 7631, -- The Immortals have recovered <number> supply [package/packages] thus far.
        KUIHLUD_OFFSET                = 7632, -- I am Kuihlud of the Inexorables. We will recover our own supplies. We need no favors from the Immortals. Our u
        IMMORTALS_OFFSET              = 7635, -- Heh heh heh... Glory to the Immortals!
        GASHARYAD_START               = 7649, -- The immortal lions will never bow to the likes of the mercenaries!
        NAREEMA_OFFSET                = 7651, -- Ahaha... Are you...serious? You want to participate in the experiments... Are you...crazy?
        GRAFT_OFFSET                  = 7663, -- The scientist grafts goobbue muscle tissue to your body. Power surges through you, but your hands feel as heav
        DANZO_OFFSET                  = 7667, -- Impressive... You have done well in finding me. But there will be no escape for you or your companions.
        OKO_OFFSET                    = 7671, -- Come, come, little hare. Come dance with the fox.
        SAIZO_OFFSET                  = 7675, -- Two weeks until retirement... Don't worry, Denzo says... Nothing can go wrong, Oko says...
        ONLY_JUNK                     = 7680, -- The area is littered with junk, but you find nothing of interest.
        OGMA_FOUND                    = 7681, -- You retrieve the OGMA!
        RED_SCORPIONS_OFFSET          = 7682, -- Alright, men! It's time to show those puny Mortals why they call us the Red Scorpions!
        IMMORTAL_SQUADS_OFFSET        = 7691, -- You think you've won? The battle hasn't even begun!
        DRACULA_OFFSET                = 7701, -- Ah, mortal! Have you come to join the night's festivities? Then let us begin with a toast...of your warm lifeb
    },

    mob =
    {
        LEUJAOAM_WORM = GetFirstID('Leujaoam_Worm'),
        QIQIRN_MINER  = GetFirstID('Qiqirn_Miner'),
        RAUBAHN       = GetFirstID('Raubahn'),
    },

    npc =
    {
        ANCIENT_LOCKBOX = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE = GetFirstID('Rune_of_Release'),
        ICE_CAGE        = GetFirstID('Ice_Cage'),
        MINING_POINTS   = GetFirstID('Mining_Point'),
        MULWAHAH        = GetFirstID('Mulwahah'),
        REMAINS         = GetFirstID('qm0'),
    }
}

return zones[xi.zone.LEUJAOAM_SANCTUM]
