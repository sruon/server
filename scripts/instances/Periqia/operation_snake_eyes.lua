-----------------------------------
-- Assault: Operation: Snake Eyes
-- !instance 56 operation_snake_eyes
-- Objective: Locate the generals
-- https://wiki.ffo.jp/html/8594.html
--
-- The Qutrub shut the way north. General Karazahm fights Merrow No.16 in one of the rooms behind it.
-- Lamia No.14 guards the next door. General Umarid is charmed, and Lamia No.17 shows up once he is half gone.
-- It is lost when one of the generals falls.
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'qutrubs' },
    { name = 'merrow', groups = { 'merrow', 'lamia_14' }, opens = { '_1kx', '_1kz' } },
    { name = 'lamia_17', groups = {}, opens = '_jk1', exits = {} },
}

local generals = { 'Karazahm', 'Umarid' }

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Karazahm' then
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    end
end

function content:onStep(instance, step)
    if step.name == 'merrow' then
        local room     = utils.randomEntry(instance:getPlaces('rooms'))
        local karazahm = self:findAll(instance, 'Karazahm')[1]
        local merrow   = self:findAll(instance, 'Merrow_No16')[1]

        karazahm:setPos(room)
        merrow:setPos(room.x - 4, room.y, room.z)
        merrow:updateEnmity(karazahm)

        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(ID.text.DOOR_OFFSET + 1)
            player:messageSpecial(ID.text.BLADES_CLASH)
        end
    elseif step.name == 'lamia_17' then
        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(ID.text.DOOR_OFFSET + 2)
        end
    end
end

function content:onTick(instance, elapsed)
    local data   = instance:getData()
    local umarid = self:findAll(instance, 'Umarid')[1]
    if
        not data.isLamiaUp and
        umarid:isAlive() and
        umarid:getHPP() <= 50
    then
        data.isLamiaUp = true

        local lamia = GetMobByID(instance:spawnGroup('lamia_17')[1], instance)
        lamia:showText(lamia, ID.text.LAMIA_17_OFFSET)
        lamia:updateEnmity(utils.randomEntry(instance:getChars()))
    end
end

function content:onMobDefeated(instance, mob)
    local name = mob:getName()
    if utils.contains(name, generals) then
        mob:showText(mob, ID.text.KARAZAHM_FALLS)
        instance:fail()
    elseif name == 'Lamia_No17' then
        mob:showText(mob, ID.text.LAMIA_17_OFFSET + 1)

        local umarid = self:findAll(instance, 'Umarid')[1]
        umarid:disengage()
        umarid:setAllegiance(xi.allegiance.PLAYER)
        umarid:showText(umarid, ID.text.UMARID_OFFSET + 2)
        instance:complete()
    end
end

function content:onTrigger(player, npc)
    local name = npc:getName()
    if
        utils.contains(name, { '_1kx', '_1kz', '_jk1' }) and
        npc:getAnimation() ~= xi.animation.OPEN_DOOR
    then
        player:messageSpecial(ID.text.DOOR_OFFSET)
        return 0
    elseif name == 'Karazahm' then
        npc:showText(npc, ID.text.KARAZAHM_OFFSET + (npc:isEngaged() and 0 or 1))
    elseif name == 'Umarid' and npc:isAlly() then
        npc:showText(npc, ID.text.UMARID_OFFSET + 3)
    end
end

return content
