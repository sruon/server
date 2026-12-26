-----------------------------------
-- Assault: Better Than One
-- !instance 63 better_than_one
-- Objective: Defeat Black Shuck
-- https://wiki.ffo.jp/html/8584.html
--
-- It howls at the start and after each quarter of its HP. Each howl does one of four things, until the next one.
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'black_shuck' },
}

local mode = { INFERNOS = 1, SPIKES = 2, GATES = 3, EVASION = 4 }

local evasion = 100 -- Capture needed

local function howl(instance, mob)
    for _, inferno in ipairs(content:findAll(instance, 'Nocuous_Inferno')) do
        DespawnMob(inferno:getID(), instance)
    end

    mob:delStatusEffectSilent(xi.effect.BLAZE_SPIKES)
    mob:delStatusEffectSilent(xi.effect.STONESKIN)
    mob:setMod(xi.mod.EVA, mob:getLocalVar('evasion'))
    mob:setMod(xi.mod.MEVA, mob:getLocalVar('magicEvasion'))

    local now = math.randomInt(1, 4)
    mob:setLocalVar('mode', now)

    if now == mode.INFERNOS then
        instance:spawnGroup('infernos')
    elseif now == mode.SPIKES then
        mob:addStatusEffect(xi.effect.BLAZE_SPIKES, { power = 40, duration = instance:getTimeLeft(), origin = mob })
        mob:addStatusEffect(xi.effect.STONESKIN, { power = 1000, duration = instance:getTimeLeft(), origin = mob })
    elseif now == mode.GATES then
        mob:useMobAbility(xi.mobSkill.GATES_OF_HADES)
    else
        mob:addMod(xi.mod.EVA, evasion)
        mob:addMod(xi.mod.MEVA, evasion)
    end
end

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Black_Shuck' then
        mob:setLocalVar('howlsAt', 100)
        mob:setLocalVar('evasion', mob:getMod(xi.mod.EVA))
        mob:setLocalVar('magicEvasion', mob:getMod(xi.mod.MEVA))
    end
end

function content:onTick(instance, elapsed)
    local mob = self:findAll(instance, 'Black_Shuck')[1]
    if
        mob:isAlive() and
        mob:isEngaged() and
        mob:getLocalVar('howlsAt') > 0 and
        mob:getHPP() <= mob:getLocalVar('howlsAt')
    then
        mob:setLocalVar('howlsAt', mob:getLocalVar('howlsAt') - 25)
        howl(instance, mob)
    end
end

return content
