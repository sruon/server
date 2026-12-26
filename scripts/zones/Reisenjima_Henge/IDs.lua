-----------------------------------
-- Area: Reisenjima_Henge
-----------------------------------
zones = zones or {}

zones[xi.zone.REISENJIMA_HENGE] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        KEYITEM_LOST                  = 6399, -- Lost key item: <keyitem>.
        ITEMS_OBTAINED                = 6404, -- You obtain <number> <item>!
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        PARTY_FALLEN                  = 7331, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        STAY_EXTENDED                 = 7333, -- Your stay has been extended by <number> minute[/s].
        OBEY                          = 7338, -- Obey... Follow the light...
        VANQUISH_TRANSCENDED          = 7339, -- Vanquish all transcended foes.
        VANQUISH_SWEETWATER           = 7340, -- Vanquish <number> sweetwater foe[/s].
        VANQUISH_SPECIFIC             = 7341, -- Vanquish 1 specific monster.
        VANQUISH_ALL                  = 7342, -- Vanquish all monsters.
        LIGHT_SHALL_COME              = 7343, -- The light shall come even if you fail to obey.
        VANQUISH_GLASSY               = 7344, -- Vanquish the [Glassy Thinker/Glassy Craver/Glassy Gorger].
        VANQUISH_BOSS                 = 7345, -- Vanquish [Kin/Gin/Kei/Kyou/Fu/Ou].
        LIGHT_FLARES_UP               = 7347, -- A spectral light flares up.
        OMENS_FROM_YOUR_FOES          = 7348, -- [There are/You sense] <number> omens from your foes!
        FOLLOW_THE_LIGHT              = 7350, -- Follow the light and carry out your charge before time runs out. You have <number> second[/s] remaining.
        CARRY_OUT_YOUR_CHARGE         = 7351, -- Carry out your charge before time runs out. You have <number> second[/s] remaining.
        FAINT_LIGHT                   = 7352, -- A faint light twinkles into existence.
        CHARGE_SKILLCHAINS            = 7354, -- <number>: Execute <number> skillchain[/s] using weapon skills on your foes!
        CHARGE_CRITICAL_HITS          = 7355, -- <number>: Deal <number> critical hit[/s] to your foes.
        CHARGE_FOES                   = 7356, -- <number>: Vanquish <number> foe[/s].
        CHARGE_SPELLS                 = 7357, -- <number>: Cast <number> spell[/s] on your foes.
        CHARGE_ABILITIES              = 7358, -- <number>: Use <number> [ability/abilities] on your foes.
        CHARGE_PHYSICAL_WS            = 7359, -- <number>: Use <number> physical weapon skill[/s] on your foes.
        CHARGE_ELEMENTAL_WS           = 7360, -- <number>: Use <number> elemental weapon skill[/s] on your foes.
        CHARGE_WEAPON_SKILLS          = 7361, -- <number>: Use <number> weapon skill[/s] on your foes.
        CHARGE_MAGIC_BURSTS           = 7362, -- <number>: Perform <number> magic burst[/s] on your foes.
        CHARGE_AUTO_ATTACK            = 7363, -- <number>: Reduce your foe's HP by at least <number> in a single auto-attack.
        BEST_AUTO_ATTACK              = 7364, -- <number>: You have reduced your foe's HP by <number> in a single auto-attack.
        CHARGE_WS_DAMAGE              = 7365, -- <number>: Reduce your foe's HP by at least <number> using a single weapon skill.
        BEST_WS_DAMAGE                = 7366, -- <number>: You have reduced your foe's HP by <number> using a single weapon skill.
        CHARGE_MAGIC_DAMAGE           = 7367, -- <number>: Reduce your foe's HP by at least <number> using a single magic attack without performing a magic burst.
        BEST_MAGIC_DAMAGE             = 7368, -- <number>: You have reduced your foe's HP by <number> using a single magic attack without performing a magic burst.
        CHARGE_BURST_DAMAGE           = 7369, -- <number>: Reduce your foe's HP by at least <number> using a single magic burst.
        BEST_BURST_DAMAGE             = 7370, -- <number>: You have reduced your foe's HP by <number> using a single magic burst.
        CHARGE_CURES                  = 7371, -- <number>: Restore at least <number> HP <number> time[/s].
    },
    mob =
    {
    },
    npc =
    {
        ETHEREAL_INGRESS = GetFirstID('Ethereal_Ingress'),
    },
}

return zones[xi.zone.REISENJIMA_HENGE]
