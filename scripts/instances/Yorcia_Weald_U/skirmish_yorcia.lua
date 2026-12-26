-----------------------------------
-- Skirmish: Yorcia Weald
-- !addkeyitem yorcia_simulacrum
-- !setplayervar <player> SkirmishRank 1
-----------------------------------
local ID = zones[xi.zone.YORCIA_WEALD_U]
-----------------------------------
local content = InstanceSkirmish:new()

content.map        = 1
content.rank       = 1
content.goals      = { 15, 25 }
content.objectives = { 'DEFEND_CANTONMENT', 'DEFEND_CANTONMENT_LONGER' }
content.rewards    =
{
    xi.item.EUDAEMON_CAPE,
    xi.item.LEBONDOPT_WING,
    xi.item.VIAL_OF_DRAGON_BLOOD,
    xi.item.GENDEWITHA_GAGES,
    xi.item.OTRONIF_HARNESS,
}

-- When each wave begins. Two of its foes leave the dens every half a minute.
local waves =
{
    { at = 30,   group = 'wave_1' },
    { at = 480,  group = 'wave_2' },
    { at = 850,  group = 'wave_3' },
    { at = 1190, group = 'wave_4' },
}

local pairEvery = 30

function content:onTick(instance, elapsed)
    if
        elapsed > 0 and
        elapsed % 60 == 0
    then
        self:addProgress(instance, 1)
    end

    for _, wave in ipairs(waves) do
        local since = elapsed - wave.at
        if
            since >= 0 and
            since % pairEvery == 0
        then
            for _, mobId in ipairs(instance:spawnGroup(wave.group, 2)) do
                GetMobByID(mobId, instance):updateEnmity(GetMobByID(ID.mob.CANTONMENT, instance))
            end
        end
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getID() == ID.mob.CANTONMENT then
        for _, player in pairs(instance:getChars()) do
            player:messageSpecial(ID.text.CANTONMENT_DESTROYED)
        end

        instance:fail()
    end
end

return content
