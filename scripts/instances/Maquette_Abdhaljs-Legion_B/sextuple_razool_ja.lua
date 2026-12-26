-----------------------------------
-- Ambuscade: Sextuple Razool Ja
-- https://wiki.ffo.jp/html/38002.html
--
-- Three to six of them, each with an element it absorbs. One that falls leaves the others stronger: in magic if it still had its
-- staff, or else in arms. They throw it away once they are silenced.
-- TODO: Hurl Anathema and their other skills, and how strong they get
-----------------------------------
local ID = zones[xi.zone.MAQUETTE_ABDHALJS_LEGION_B]
-----------------------------------
local content = InstanceAmbuscade:new()

content.steps =
{
    { name = 'razool_ja', groups = { 'front' } },
}

-- By difficulty, the hardest first.
local others = { 'back', 'back', 'back', 'back_middle' }

-- In the order of their ids.
local absorbs =
{
    xi.mod.ICE_ABSORB,
    xi.mod.FIRE_ABSORB,
    xi.mod.LTNG_ABSORB,
    xi.mod.WIND_ABSORB,
    xi.mod.WATER_ABSORB,
    xi.mod.EARTH_ABSORB,
}

function content:pickSteps(instance, steps)
    table.insert(steps[1].groups, others[self:getDifficulty(instance)])

    return steps
end

function content:onStep(instance, step)
    for number, mobId in ipairs(self:getStepMobs(instance)) do
        local mob = GetMobByID(mobId, instance)
        if mob then
            mob:setMod(absorbs[number], 100)
        end
    end
end

function content:onTick(instance, elapsed)
    for _, mob in pairs(instance:getMobs()) do
        if mob:isAlive() and mob:hasStatusEffect(xi.effect.SILENCE) then
            mob:setLocalVar('threwStaff', 1)
        end
    end
end

function content:onMobDefeated(instance, mob)
    local hadStaff = mob:getLocalVar('threwStaff') == 0
    local mods     = hadStaff and { xi.mod.MATT, xi.mod.MDEF } or { xi.mod.ATTP, xi.mod.DEFP }
    local message  = hadStaff and ID.text.WISDOM_FLOWS or ID.text.PROWESS_FLOWS

    for _, other in pairs(instance:getMobs()) do
        if other:isAlive() then
            for _, mod in ipairs(mods) do
                other:addMod(mod, 50) -- Capture needed
            end
        end
    end

    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(message)
    end
end

return content
