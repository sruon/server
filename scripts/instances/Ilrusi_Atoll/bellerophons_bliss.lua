-----------------------------------
-- Assault: Bellerophon's Bliss
-- !instance 55 bellerophons_bliss
-- Objective: Defeat Khimaira 14X
-- https://wiki.ffo.jp/html/8571.html
--
-- Megomak rolls a die for Khimaira's next technique, which it may or may not do. He leaves when he is nearly down.
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'khimaira' },
}

local rollsEach = 38 -- Seconds in the capture
local obeys     = 75 -- Percent. Six of eight in the capture.
local leavesAt  = 10

local techniques =
{
    xi.mobSkill.TENEBROUS_MIST,
    xi.mobSkill.THUNDERSTRIKE,
    xi.mobSkill.TOURBILLION,
    xi.mobSkill.DREADSTORM,
    xi.mobSkill.FOSSILIZING_BREATH,
    xi.mobSkill.PLAGUE_SWIPE,
}

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Martial_Maestro_Megomak' then
        mob:setUnkillable(true)
        mob:addListener('ENGAGE', 'MEGOMAK_GREETS', function(mobArg)
            if mobArg:getLocalVar('hasGreeted') == 0 then
                mobArg:setLocalVar('hasGreeted', 1)
                mobArg:showText(mobArg, ID.text.MEGOMAK_OFFSET)
            end
        end)
    end
end

local function roll(megomak, khimaira)
    local number = math.randomInt(1, #techniques)
    megomak:showText(megomak, ID.text.MEGOMAK_OFFSET + 2)
    megomak:timer(3000, function(megomakArg)
        megomakArg:showText(megomakArg, ID.text.MEGOMAK_OFFSET + 3, number)
    end)

    khimaira:timer(6000, function(khimairaArg)
        if not khimairaArg:isAlive() then
            return
        end

        khimairaArg:showText(khimairaArg, ID.text.MEGOMAK_OFFSET + 4)
        if math.randomInt(1, 100) <= obeys then
            khimairaArg:useMobAbility(techniques[number])
            megomak:showText(megomak, ID.text.MEGOMAK_OFFSET + 5)
            khimairaArg:showText(khimairaArg, ID.text.MEGOMAK_OFFSET + 6)
        else
            megomak:showText(megomak, ID.text.MEGOMAK_OFFSET + 7)
            khimairaArg:showText(khimairaArg, ID.text.MEGOMAK_OFFSET + 8)
        end
    end)
end

function content:onTick(instance, elapsed)
    local megomak  = self:findAll(instance, 'Martial_Maestro_Megomak')[1]
    local khimaira = self:findAll(instance, 'Khimaira_14X')[1]
    if megomak:getLocalVar('hasLeft') == 1 or not megomak:isAlive() then
        return
    end

    if megomak:getHPP() <= leavesAt then
        megomak:setLocalVar('hasLeft', 1)
        megomak:showText(megomak, ID.text.MEGOMAK_OFFSET + 11)
        megomak:timer(11000, function(megomakArg)
            megomakArg:showText(megomakArg, ID.text.MEGOMAK_OFFSET + 12)
            DespawnMob(megomakArg:getID(), instance)
        end)
    elseif khimaira:isAlive() and khimaira:isEngaged() then
        local fought = khimaira:getLocalVar('fought') + 1
        khimaira:setLocalVar('fought', fought % rollsEach)
        if fought == rollsEach then
            roll(megomak, khimaira)
        end
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getName() == 'Khimaira_14X' then
        mob:showText(mob, ID.text.MEGOMAK_OFFSET + 9)

        local megomak = self:findAll(instance, 'Martial_Maestro_Megomak')[1]
        if megomak:isAlive() then
            megomak:showText(megomak, ID.text.MEGOMAK_OFFSET + 10)
            DespawnMob(megomak:getID(), instance)
        end
    end
end

return content
