-----------------------------------
-- Meeble Burrows: messages
-- They are in the entity lists of the burrows, not in those of the three zones, so they are not in IDs.lua. All burrows have the same ones.
-----------------------------------
return
{
    REACHED_UP_TO          = 7069, -- Congratulations, explorer! You have successfully completed up to research goal No. <number>!
    REACHED                = 7070, -- You have completed a research goal!
    TIME_LIMIT             = 7071, -- Time limit: <number> [minute/minutes] (Earth time).
    CLEARED_UP_TO          = 7072, -- You have cleared up to goal <number> of the <course> <number> expedition, receiving <number> research mark[/s].
    CLEARED                = 7073, -- You have successfully completed <course> research expedition <number>! You have been awarded <number> research mark[/s].
    WORMS_OBTAINED         = 7074, -- You have received a total of <number> [Wizened Tunnel Worm/Wizened Morion Worm/Wizened Phantom Worm][/s]. Total: <number> (Max: <number>).
    FAILED                 = 7075, -- Your expedition has failed and you will now be removed from Meeble Burrows.
    TIME_REMAINING_MINUTES = 7079, -- Time remaining: <number> minute[/s] (Earth time).
    TIME_REMAINING_SECONDS = 7080, -- Time remaining: <number> second[/s] (Earth time).
    PARTY_FALLEN           = 7081, -- All party members have fallen in battle. Exiting in <number> minute[/s].
    TIME_SET               = 7082, -- The time remaining to complete your objectives has been set to <number> minute[/s] (Earth time).
    DISCOVERED             = 7112, -- Your foes have discovered you!
    OLLEK_FAMISHED         = 7113, -- Ollek looks positively famished!
    OLLEK_EATS             = 7114, -- Ollek is really gulping down the <item>!
    OLLEK_CONTENT          = 7115, -- Ollek looks relatively content.
    OLLEK_SATISFIED        = 7116, -- Ollek is incredibly satisfied.
    OLLEK_BEAMS            = 7117, -- Ollek is positively beaming with glee!
    ENEMIES_DEFEATED       = 7118, -- Enemies defeated: <number>/<number>.
    TARGET_DISCOVERED      = 7120, -- You have discovered a ??? target! Rejoice!
    ALREADY_DISCOVERED     = 7121, -- This ??? has already been discovered.
    GOAL_REACHED           = 7122, -- You have reached the goal!
    ALREADY_AT_GOAL        = 7123, -- You seem to have arrived at your destination.
    ARRIVED_AT_POINT       = 7124, -- You have arrived at Point <number>!
    BEEN_AT_POINT          = 7125, -- You've already been here before.
    OTHER_POINT_FIRST      = 7126, -- Your keen adventurer's sense tells you that all party members should head to Point <number> before coming here.
    VANQUISH_ALL           = 7136, -- Goal 1: Vanquish <number> enemies. Goal 2: Vanquish <number> enemies. Goal 3: Vanquish all enemies.
    VANQUISH_EFTS          = 7137, -- Goal 1: Vanquish the Pugnacious Eft. Goal 2: Vanquish the Pugnacious Eft and all the Feeble Efts. Goal 3: Vanquish all enemies.
    EXAMINE                = 7138, -- Goal 1: Examine <number> ??? target[/s]. Goal 2: Examine <number> ??? target[/s]. Goal 3: Examine <number> ??? target[/s] without being detected.
    EXTINGUISH             = 7139, -- Goal 1: Extinguish <number> Subterranean Safepoint[/s]. Goal 2: ... Goal 3: ...
    ARRIVE                 = 7140, -- Goal 1: Arrive at the Goal with at least <number> party member[/s]. Goal 2: Arrive at the Goal with all party members. Goal 3: Ensure all party members arrive at the Goal undetected.
    VANQUISH_SOME          = 7141, -- Goal 1: Vanquish <number> [enemy/enemies]. Goal 2: ... Goal 3: Vanquish <number> [enemy/enemies], but leave the Snarling Meebles alone!
    FEED                   = 7142, -- Goal 1: Acquire and feed <number> <item> to Ollek. Goal 2: ... Goal 3: ...
    ARRIVE_IN_TIME         = 7143, -- Goal 1: Ensure one party member arrives at the Goal within <number> minute[/s]. Goal 2: Ensure all party members arrive at the Goal within <number> minute[/s]. Goal 3: ...
    ALTERNATE              = 7144, -- Goal 1: Alternately vanquish <number> Varanefts and Tectochuks. Goal 2: ... Goal 3: ...
    SURVIVE                = 7145, -- Goal 1: Withstand the enemy's assault for <number> minute[/s]. Goal 2: ... Goal 3: Withstand the enemy's assault for <number> minute[/s] without a single KO.
    POINTS                 = 7146, -- Goal 1: Ensure one person in the party arrives at Point 1. Goal 2: Ensure everyone in the party gets from Point 1 to Point 2. Goal 3: Ensure everyone in the party gets from Point 1 to Point 3 without a single KO.
    VANQUISH_COUNTED       = 7148, -- Goal 1: Vanquish <number> [enemy/enemies]. Goal 2: ... Goal 3: ...
    PAIRS                  = 7149, -- Goal 1: Simultaneously vanquish <number> Hirudinids and Stagdellas, in pairs. Goal 2: ... Goal 3: ...
    BOSS                   = 7151, -- Goal: ???
    SAFEPOINT_EXTINGUISHED = 7162, -- You have extinguished a Subterranean Safepoint!
    TEMP_ITEM_OBTAINED     = 7166, -- You received the temporary item <item>!
    TEMP_ITEM_HELD         = 7167, -- You already have <item>.
}
