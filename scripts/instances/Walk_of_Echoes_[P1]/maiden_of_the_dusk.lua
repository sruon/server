-----------------------------------
-- Maiden of the Dusk (High-Tier Mission Battlefield)
-- !addkeyitem maiden_phantom_gem
--
-- Very Easy only: Lady Lilith, without Spite Wardens and without Lilith Ascendant.
-----------------------------------
local ID = zones[xi.zone.WALK_OF_ECHOES_P1]
-----------------------------------
local content = InstanceHighTier:new()

-- The gyves around the field strike whoever comes close, about every six seconds.
function content:onTick(instance, elapsed)
    if elapsed % 6 ~= 0 then
        return
    end

    for _, gyveId in ipairs(ID.mob.RING_GYVES) do
        local gyve = GetMobByID(gyveId, instance)
        if gyve and gyve:isAlive() then
            for _, player in pairs(instance:getChars()) do
                if player:isAlive() and gyve:checkDistance(player) <= 6 then
                    gyve:useMobAbility(xi.mobSkill.GYVES_ATTACK, player)
                    break
                end
            end
        end
    end
end

-- One chapter for everyone, besides what goes to the treasure pool.
function content:onComplete(instance)
    for _, mob in pairs(instance:getMobs()) do
        if mob:isAlive() then
            DespawnMob(mob:getID(), instance)
        end
    end

    for _, player in pairs(instance:getChars()) do
        local chapter = math.randomInt(xi.item.COPY_OF_REMS_TALE_CHAPTER_6, xi.item.COPY_OF_REMS_TALE_CHAPTER_10)
        if npcUtil.giveItem(player, chapter, { silent = true }) then
            player:messageSpecial(ID.text.YOU_OBTAIN_ITEM, chapter, 1)
        else
            player:messageSpecial(ID.text.ITEM_CANNOT_BE_OBTAINED, chapter)
        end
    end
end

return content
