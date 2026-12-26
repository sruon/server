-----------------------------------
-- Quest: Fire in the Hole
-- https://ffxiclopedia.fandom.com/wiki/Fire_in_the_Hole
--
-- Adelheid walks to the siege turret once she is asked to, and must not fall. Quadav come for her at five places, and she goes
-- on when all of them are down. Her way, and who comes when, are the same in three captures.
-----------------------------------
local ID = zones[xi.zone.RUHOTZ_SILVERMINES]
-----------------------------------
local content = InstanceCrystalWar:new()

content.quest    = xi.quest.id.crystalWar.FIRE_IN_THE_HOLE
content.var      = 'Prog'
content.before   = 1
content.after    = 3
content.lost     = 2
content.mustLive = { 'Adelheid' }

-- Once a step with an exit is done, she walks to the next place. The quadav come from the two sides in from.
content.steps =
{
    { name = 'briefing', groups = {}, exits = { [1] = 'place_1' } },
    { name = 'place_1', groups = { 'five' }, exits = { [1] = 'place_2' }, from = { { 287.0, -24.4, -62.0 } } },
    { name = 'place_2', groups = { 'three' }, exits = { [1] = 'place_3' }, from = { { 340.0, -24.4, -81.0 }, { 330.5, -24.3, -98.2 } } },
    { name = 'place_3', groups = { 'seven' }, exits = { [1] = 'place_4' }, from = { { 311.4, -24.2, -23.4 }, { 250.0, -24.8, -14.0 } } },
    { name = 'place_4', groups = { 'four' }, from = { { 226.9, -15.3, -36.6 }, { 215.3, -14.6, -82.3 } } },
    { name = 'place_4_more', groups = { 'more' }, exits = { [1] = 'place_5' }, from = { { 228.9, -15.5, -36.4 }, { 223.8, -14.6, -80.8 } } },
    { name = 'place_5', groups = { 'three' }, from = { { 220.4, -16.2, -184.1 } } },
    { name = 'place_5_more', groups = { 'more' }, from = { { 224.9, -16.2, -185.7 } } },
    { name = 'place_5_last', groups = { 'last' }, exits = {}, from = { { 220.1, -16.4, -178.0 } } },
}

-- To each of the places, and then to the turret.
local route =
{
    {
        { 171.5, -0.7, -65.2 }, { 178.2, -0.5, -69.1 }, { 185.6, -0.6, -71.9 }, { 191.9, -1.7, -67.6 },
        { 192.5, -5.5, -59.9 }, { 195.7, -7.7, -67.2 }, { 200.3, -11.3, -61.1 }, { 200.4, -15.6, -53.4 },
        { 205.0, -18.6, -59.9 }, { 212.6, -20.6, -62.5 }, { 219.8, -20.3, -59.9 }, { 227.9, -21.8, -59.3 },
        { 235.8, -23.8, -59.1 }, { 245.0, -24.4, -59.3 },
    },
    {
        { 251.4, -24.4, -57.2 }, { 258.1, -24.6, -61.0 }, { 265.7, -24.6, -61.6 }, { 273.9, -24.4, -61.7 },
        { 281.8, -24.3, -61.4 }, { 289.0, -24.6, -64.6 }, { 294.6, -24.6, -69.7 }, { 298.8, -24.4, -76.6 },
        { 299.3, -24.1, -84.2 }, { 300.2, -24.0, -91.9 }, { 306.4, -24.2, -96.3 }, { 313.5, -24.4, -98.8 },
        { 321.1, -24.3, -99.2 }, { 329.1, -24.3, -98.3 }, { 335.4, -24.3, -93.7 }, { 339.2, -24.4, -87.2 },
        { 339.5, -24.4, -79.0 }, { 339.4, -24.4, -70.8 }, { 339.2, -24.4, -65.3 },
    },
    {
        { 339.2, -24.4, -63.1 }, { 339.9, -24.4, -55.3 }, { 339.7, -24.4, -47.0 }, { 339.5, -24.0, -39.2 },
        { 339.1, -24.2, -31.0 }, { 335.3, -24.2, -23.9 }, { 328.6, -24.3, -19.9 }, { 320.6, -24.4, -19.5 },
        { 312.8, -24.3, -21.2 }, { 305.6, -24.3, -19.0 }, { 304.6, -24.4, -10.5 }, { 299.6, -24.5, -4.5 },
        { 298.4, -24.2, 3.5 }, { 294.8, -24.7, 10.3 }, { 284.3, -24.4, 20.6 }, { 290.6, -24.4, 18.9 },
    },
    {
        { 291.8, -24.3, 19.2 }, { 284.1, -24.4, 20.7 }, { 276.6, -24.4, 21.0 }, { 269.2, -24.4, 18.4 },
        { 263.4, -24.2, 13.5 }, { 257.7, -24.4, 7.9 }, { 256.4, -24.2, -0.1 }, { 253.9, -24.6, -7.6 },
        { 249.8, -24.7, -14.4 }, { 243.5, -24.4, -18.7 }, { 235.7, -23.2, -20.2 }, { 230.4, -19.2, -26.1 },
        { 227.9, -16.0, -33.8 }, { 221.9, -14.6, -38.6 }, { 217.5, -14.6, -45.0 }, { 214.3, -14.5, -52.5 },
        { 212.9, -14.4, -59.3 },
    },
    {
        { 212.7, -14.4, -60.6 }, { 209.6, -14.6, -67.8 }, { 212.4, -14.4, -75.4 }, { 219.7, -13.9, -79.2 },
        { 226.7, -15.1, -82.3 }, { 229.3, -18.0, -89.5 }, { 233.3, -22.1, -96.3 }, { 240.6, -24.1, -98.7 },
        { 248.2, -24.4, -99.8 }, { 255.0, -24.3, -104.4 }, { 259.0, -24.3, -110.9 }, { 259.4, -24.3, -118.8 },
        { 258.6, -22.1, -126.5 }, { 254.5, -19.6, -133.5 }, { 248.0, -17.9, -138.1 }, { 240.3, -16.3, -138.9 },
        { 232.2, -16.3, -140.4 }, { 220.1, -15.8, -144.9 },
    },
    {
        { 219.6, -16.0, -149.2 }, { 219.5, -16.2, -156.7 }, { 219.3, -16.3, -164.7 }, { 219.5, -16.2, -171.4 },
    },
}

local function say(instance, line)
    local adelheid = GetMobByID(ID.mob.ADELHEID, instance)
    if adelheid then
        adelheid:showText(adelheid, line)
    end
end

function content:onTrigger(player, npc)
    local instance = player:getInstance()
    local data     = instance:getData()
    if
        npc:getID() == ID.mob.ADELHEID and
        not data.leg
    then
        data.leg   = 1
        data.point = 1
        say(instance, ID.text.ADELHEID_BRIEFING)
    end
end

function content:onStep(instance, step)
    local data = instance:getData()
    if not step.from then
        return
    end

    -- She has a line for when they come, and one for when they are gone, at each place.
    if string.match(step.name, '%d$') then
        say(instance, ID.text.ADELHEID_ATTACKED + (data.leg - 1) * 2)
    end

    local adelheid = GetMobByID(ID.mob.ADELHEID, instance)
    for number, mobId in ipairs(self:getStepMobs(instance)) do
        local mob = GetMobByID(mobId, instance)
        if mob and adelheid then
            local from = step.from[number % #step.from + 1]
            mob:setPos(from[1], from[2], from[3])
            mob:updateEnmity(adelheid)
        end
    end
end

function content:onStepDone(instance, step)
    local data = instance:getData()
    if step.from and step.exits then
        say(instance, ID.text.ADELHEID_ATTACKED + (data.leg - 1) * 2 + 1)
        data.isThere = false
        data.leg     = data.leg + 1
        data.point   = 1
    end
end

function content:onTick(instance, elapsed)
    local data     = instance:getData()
    local adelheid = GetMobByID(ID.mob.ADELHEID, instance)
    if not data.leg or data.isThere or not adelheid then
        return
    end

    local leg = route[data.leg]
    while leg[data.point] and adelheid:checkDistance(unpack(leg[data.point])) < 4 do
        data.point = data.point + 1
    end

    if data.point > #leg then
        data.isThere = true
        adelheid:clearPath()

        -- Or else she goes back to where she came from after the fight.
        adelheid:setSpawn(adelheid:getXPos(), adelheid:getYPos(), adelheid:getZPos(), adelheid:getRotPos())

        if data.leg == #route then
            instance:complete()
        else
            self:takeExit(instance, 1)
        end
    elseif not adelheid:isFollowingPath() then
        local rest = {}
        for number = data.point, #leg do
            for _, coordinate in ipairs(leg[number]) do
                table.insert(rest, coordinate)
            end
        end

        adelheid:pathThrough(rest, xi.path.flag.SCRIPT)
    end
end

return content
