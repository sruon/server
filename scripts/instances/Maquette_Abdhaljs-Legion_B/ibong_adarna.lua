-----------------------------------
-- Ambuscade: Ibong Adarna
-- https://wiki.ffo.jp/html/36862.html
--
-- Three things each bring up a Golden Bomb once. It blows itself up, and is worth a bonus.
-----------------------------------
local content = InstanceAmbuscade:new()

content.steps =
{
    { name = 'ibong' },
}

local bombBonus      = 100
local skillsForBomb  = 10
local effectsForBomb = { 5, 5, 4, 3, 3 } -- By difficulty, the hardest first

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.skills  = 0
    data.reasons = {}
end

function content:onMobSpawn(instance, mob)
    if mob:getName() ~= 'Ibong_Adarna' then
        return
    end

    mob:addListener('WEAPONSKILL_STATE_EXIT', 'IBONG_SKILLS', function(ibong, skillId, wasExecuted)
        if wasExecuted then
            local data = instance:getData()
            data.skills = data.skills + 1
        end
    end)
end

function content:onTick(instance, elapsed)
    local data  = instance:getData()
    local ibong = GetMobByID(self:getStepMobs(instance)[1], instance)
    if not ibong or not ibong:isEngaged() then
        return
    end

    local isMet =
    {
        hpp     = ibong:getHPP() < 50,
        skills  = data.skills >= skillsForBomb,
        effects = ibong:countEffectWithFlag(xi.effectFlag.ERASABLE) >= effectsForBomb[self:getDifficulty(instance)],
    }

    for reason, met in pairs(isMet) do
        if met and not data.reasons[reason] then
            data.reasons[reason] = true

            for _, mobId in ipairs(instance:spawnGroup('bombs', 1)) do
                local bomb = GetMobByID(mobId, instance)
                if bomb then
                    bomb:setPos(ibong:getPos())
                    bomb:updateEnmity(ibong:getTarget())
                    bomb:useMobAbility(xi.mobSkill.SELF_DESTRUCT_BOMB)
                end
            end
        end
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getName() == 'Bozzetto_Golden_Bomb' then
        self:addBonus(instance, bombBonus)
    end
end

return content
