-----------------------------------
-- Omen
-- !addkeyitem mystical_canteen
--
-- Bosses use no moves of their own yet.
-- TODO: The Glassy Thinker, the paths of Kin, Gin, Kei and Fu, Ou, and the floors with treasure. None of them are captured.
-----------------------------------
local ID = zones[xi.zone.REISENJIMA_HENGE]
-----------------------------------
local content = InstanceOmen:new()

local minutes = utils.minutes

-- exits   The lights in the menu.
content.steps =
{
    {
        name    = 'first',
        stage   = 1,
        charges = 3,
        time    = minutes(3),
        light   = 'first_light',
        merit   = 50,
        exits   = { [1] = 'second' },
    },
    {
        name      = 'second',
        stage     = 2,
        floor     = 1,
        arrival   = 'second',
        addedTime = minutes(10),
        charges   = 3,
        time      = minutes(3),
        light     = 'second_light',
        merit     = 50,
        exits     = { [1] = { 'glassy_craver', 'glassy_gorger' }, [10] = 'smaller_light' },
    },
    {
        name      = 'glassy_craver',
        stage     = 3,
        floor     = 2,
        arrival   = 'glassy',
        addedTime = minutes(10),
        foe       = { ID.text.VANQUISH_GLASSY, 1 },
        light     = 'glassy_light',
        merit     = 50,
        exits     = { [6] = 'kyou_path' },
    },
    {
        name      = 'glassy_gorger',
        stage     = 3,
        floor     = 2,
        arrival   = 'glassy',
        addedTime = minutes(10),
        foe       = { ID.text.VANQUISH_GLASSY, 2 },
        light     = 'glassy_light',
        merit     = 50,
        exits     = { [6] = 'kyou_path' },
    },
    {
        name      = 'kyou_path',
        stage     = 8,
        floor     = 7,
        arrival   = 'kyou_path',
        addedTime = minutes(20),
        charges   = 5,
        time      = minutes(5),
        light     = 'room_light',
        merit     = 50,
        exits     = { [1] = 'kyou' },
    },
    {
        name      = 'kyou',
        stage     = 13,
        floor     = 12,
        arrival   = 'kyou',
        addedTime = minutes(10),
        foe       = { ID.text.VANQUISH_BOSS, 3 },
        light     = 'kyou_light',
        merit     = 50,
        exits     = {},
    },
    {
        name      = 'smaller_light',
        stage     = 15,
        floor     = 16,
        arrival   = 'smaller_light',
        addedTime = minutes(30),
        charges   = 10,
        time      = minutes(10),
        light     = 'room_light',
        merit     = 110,
        killMerit = 1,
        exits     = {},
    },
}

function content:onStepDone(instance, step)
    if step.name ~= 'kyou' then
        return
    end

    for _, player in pairs(instance:getChars()) do
        npcUtil.giveKeyItem(player, xi.keyItem.KYOUS_BEAD)
        player:addTitle(xi.title.KYOU_KILLER)
    end
end

return content
