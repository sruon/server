-----------------------------------
-- light_in_the_darkness
-- !instance 93 light_in_the_darkness
-- MINE_SHAFT_KEY : !addkeyitem 961
--
-- WIKI:
-- - After a cutscene, you will find 9 Sapphirine Quadav and 1 Sapphire Quadav.
-- - Kill any 7 Quadav to complete the objective.
-- - You have 30 minutes to complete the objective.
-- - The Quadav will appear rather close to the player characters, in front of them. Moving away from them before any comes close enough, will give time to prepare for battle without aggravating them.
-- - The Quadav are in three groups of three Sapphirine Quadav with the Sapphire Quadav slowly roaming between the three groups.
-- - The Sapphire Quadav has about 2000 HP and can use Benediction.
-- - Killing the Sapphire Quadav will cause the Sapphirine Quadav to scatter, making it easier to pick them off one by one.
-- - They will still be aggressive as usual after scattering, but only after they stop "fleeing".
-- - It is possible to kill them one by one, as long as the Quadav of choice is a good distance from the other two in the group.
-- - They all have fairly low HP and Defense but are highly resistant or immune to Gravity and Bind.
-- - They have True Hearing.
-- - Trusts are allowed.
-----------------------------------
local ID = zones[xi.zone.RUHOTZ_SILVERMINES]
-----------------------------------
local content = Instance:new()

content.steps =
{
    { name = 'quadav', count = 7 },
}

function content:onFirstEnter(player, instance)
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
end

function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        local questProgress = xi.quest.getVar(player, xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.LIGHT_IN_THE_DARKNESS, 'Prog')
        if questProgress == 4 or questProgress == 7 then
            xi.quest.setVar(player, xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.LIGHT_IN_THE_DARKNESS, 'Prog', 5)
        end
    end
end

-- A new key costs less after a loss.
function content:onFail(instance)
    for _, player in pairs(instance:getChars()) do
        if xi.quest.getVar(player, xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.LIGHT_IN_THE_DARKNESS, 'Prog') == 4 then
            xi.quest.setVar(player, xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.LIGHT_IN_THE_DARKNESS, 'Prog', 7)
        end
    end
end

return content
