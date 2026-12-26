-----------------------------------
-- Campaign Op: Brave Dawn I (San d'Oria)
-- https://www.bg-wiki.com/ffxi/Brave_Dawn_I_(S)
--
-- A soldier trains on a crab. It has to last until he is into it, and then has to fall.
-- TODO: Campaign Ops. Until then, anyone may go, and there is no reward
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
local content = Instance:new()

content.steps =
{
    { name = 'training', groups = { 'crab' }, exits = {} },
}

-- Seconds since the soldier drew, from a capture.
local drawsAfter   = 38
local reportsEvery = 30
local trainsHarder = 153
local hasVigor     = 227

local function tellAll(instance, message)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(message)
    end
end

function content:onTick(instance, elapsed)
    self:letAlliesFight(instance, elapsed, drawsAfter)

    local beganAt = instance:getData().beganAt
    if not beganAt or self:isStepDone(instance) then
        return
    end

    local trained = elapsed - beganAt
    if trained == trainsHarder then
        tellAll(instance, ID.text.SOLDIER_TRAINS_HARDER)
    elseif trained == hasVigor then
        tellAll(instance, ID.text.SOLDIER_HAS_VIGOR)
    elseif
        trained < trainsHarder and
        trained > 0 and
        trained % reportsEvery == 0
    then
        tellAll(instance, ID.text.SOLDIER_UNFOCUSED)
    end
end

function content:onStepDone(instance, step)
    local beganAt = instance:getData().beganAt
    local elapsed = instance:getTimeLimit() - instance:getTimeLeft()
    if beganAt and elapsed - beganAt >= hasVigor then
        tellAll(instance, ID.text.TRAINING_SUCCESS)
        tellAll(instance, ID.text.OPERATION_COMPLETE)
        instance:complete()
    else
        tellAll(instance, ID.text.TRAINING_FAILURE)
        tellAll(instance, ID.text.OPERATION_FAILED)
        instance:fail()
    end
end

function content:onMobDefeated(instance, mob)
    if mob:isAlly() then
        tellAll(instance, ID.text.TRAINING_FAILURE)
        tellAll(instance, ID.text.OPERATION_FAILED)
        instance:fail()
    end
end

return content
