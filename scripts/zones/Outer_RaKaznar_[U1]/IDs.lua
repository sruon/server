-----------------------------------
-- Area: Outer_RaKaznar_U1
-----------------------------------
zones = zones or {}

zones[xi.zone.OUTER_RAKAZNAR_U1] =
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
        TEMPORARY_ITEM_OBTAINED       = 7236, -- You obtain the temporary item: <item>!
        GALLIMAUFRY_RECEIVED          = 7238, -- <player> received <number> gallimaufry for a total of <number>.
        CHESTS_OF_A                   = 7239, -- #A treasure coffer status report: <number>/<number> #?: <number>/<number>.
        CHESTS_OF_B                   = 7240, -- #B treasure coffer status report: <number>/<number> #?: <number>/<number>.
        CHESTS_OF_C                   = 7241, -- #C treasure coffer status report: <number>/<number> #?: <number>/<number>.
        CHESTS_OF_D                   = 7242, -- #D treasure coffer status report: <number>/<number> #?: <number>/<number>.
        TIME_REMAINING_MINUTES        = 7334, -- You have <number> [minute/minutes] (Earth time) to complete the battle.
        TIME_REMAINING_SECONDS        = 7335, -- You have only <number> [second/seconds] (Earth time) remaining.
        PARTY_FALLEN                  = 7336, -- All party members have fallen in battle. Exiting in <number> [minute/minutes].
        VANQUISH_ENEMIES              = 7351, -- Primary objective: Vanquish <number> enemies.
        VANQUISH_ALL_ENEMIES          = 7352, -- Secondary objective: Vanquish all enemies.
        OBJECTIVE_COMPLETION          = 7353, -- Your objective is <number>% complete.
        SECONDARY_ACCOMPLISHED        = 7354, -- You have accomplished your secondary objective.
        DRAW_UPON_THE_POWER           = 7355, -- Draw upon the power of your <item> to materialize a treasure casket.
        NEW_OBJECTIVE                 = 7356, -- You now have a new objective.
        SPOILS_OF_PRIMARY             = 7357, -- You will reap the following spoils for accomplishing your primary objective:
        NUMBER_OF_NUMBER              = 7375, -- <number> of <number> [enemies vanquished/notorious monsters vanquished/fenestral fragments collected].
        DEFEND_CANTONMENT             = 7381, -- Primary objective: Defend the Cantonment for <number> minute[/s].
        DEFEND_CANTONMENT_LONGER      = 7382, -- Secondary objective: Defend the Cantonment for <number> minute[/s].
        CANTONMENT_DESTROYED          = 7383, -- The [Cantonment/Stockade] has been destroyed!
        COLLECT_FRAGMENTS             = 7391, -- Primary objective: Collect <number> fenestral fragment[/s].
        COLLECT_MORE_FRAGMENTS        = 7392, -- Secondary objective: Collect <number> fenestral fragment[/s].
    },
    mob =
    {
    },
    npc =
    {
        TREASURE_COFFER_OFFSET    = GetFirstID('Treasure_Coffer'),
    },
}

return zones[xi.zone.OUTER_RAKAZNAR_U1]
