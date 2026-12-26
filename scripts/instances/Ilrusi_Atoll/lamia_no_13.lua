-----------------------------------
-- Assault: Lamia No. 13
-- !instance 55 lamia_no_13
-- Objective: Eliminate Lamia No.13
-- https://wiki.ffo.jp/html/7627.html
--
-- She has charmed three soldiers. Whoever dispels one has them fight on the players' side, until her next belly dance on them.
-- Capture needed. This is from the wikis.
-- TODO: Dark Shot and Lunar Roar
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'lamia' },
}

local soldiers = { 'Fallen_Volunteer', 'Fallen_Imperial_Wizard', 'Fallen_Imperial_Trooper' }
local dancesTo = 15

local dispels =
{
    xi.magic.spell.DISPEL,
    xi.magic.spell.MAGIC_FINALE,
    xi.magic.spell.BLANK_GAZE,
    xi.magic.spell.GEIST_WALL,
}

local function changeSides(instance, mob, allegiance)
    for _, player in pairs(instance:getChars()) do
        mob:resetEnmity(player)
    end

    mob:disengage()
    mob:setAllegiance(allegiance)
end

function content:onMobSpawn(instance, mob)
    if utils.contains(mob:getName(), soldiers) then
        mob:addListener('MAGIC_TAKE', 'SOLDIER_DISPELLED', function(target, caster, spell)
            if
                not target:isAlly() and
                caster:isPC() and
                utils.contains(spell:getID(), dispels)
            then
                changeSides(instance, target, xi.allegiance.PLAYER)
            end
        end)
    elseif mob:getName() == 'Lamia_No13' then
        mob:addListener('WEAPONSKILL_STATE_EXIT', 'LAMIA_DANCES', function(lamia, skillId, wasExecuted)
            local target = lamia:getTarget()
            if
                skillId ~= xi.mobSkill.BELLY_DANCE or
                not wasExecuted or
                not target or
                not utils.contains(target:getName(), soldiers)
            then
                return
            end

            for _, name in ipairs(soldiers) do
                local soldier = self:findAll(instance, name)[1]
                if soldier:isAlive() and soldier:checkDistance(lamia) < dancesTo then
                    changeSides(instance, soldier, xi.allegiance.MOB)
                end
            end
        end)
    end
end

function content:onTick(instance, elapsed)
    local lamia = self:findAll(instance, 'Lamia_No13')[1]
    if not lamia:isAlive() then
        return
    end

    for _, name in ipairs(soldiers) do
        local soldier = self:findAll(instance, name)[1]
        if soldier:isAlive() and soldier:isAlly() and not soldier:isEngaged() then
            soldier:engage(lamia:getTargID())
        end
    end
end

return content
