-----------------------------------
-- Assault: The Susanoo Shuffle
-- !instance 66 the_susanoo_shuffle
-- Objective: Defeat Orochi
-- https://wiki.ffo.jp/html/8575.html
--
-- Every few minutes Orochi gets drunk for half a minute, and turns its tail on whoever it is after.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'orochi' },
}

-- Seconds. In the capture 343, 547, 753 and 938 after the start, for 29 to 32.
local thrashesEach = 205
local thrashesFor  = 30
local tailEach     = 5

function content:onTick(instance, elapsed)
    local orochi = self:findAll(instance, 'Orochi')[1]
    if not orochi or not orochi:isAlive() or not orochi:isEngaged() then
        return
    end

    local fought = orochi:getLocalVar('fought') + 1
    orochi:setLocalVar('fought', fought)

    local second = fought % thrashesEach
    if fought < thrashesEach then
        return
    end

    if second == 0 then
        orochi:showText(orochi, ID.text.OROCHI_OFFSET)
    elseif second == thrashesFor then
        orochi:showText(orochi, ID.text.OROCHI_OFFSET + 1)
    elseif second < thrashesFor and second % tailEach == 0 then
        orochi:useMobAbility(xi.mobSkill.SERPENTINE_TAIL)
    end
end

return content
