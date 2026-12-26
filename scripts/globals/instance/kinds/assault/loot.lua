-----------------------------------
-- Ancient Lockbox
-- What it holds is in the assault block of instances.yaml.
-----------------------------------
xi = xi or {}
xi.assault = xi.assault or {}
-----------------------------------

xi.assault.onLockboxTrigger = function(player, npc)
    local instance = player:getInstance()
    if
        not instance or
        not instance:completed() or
        npc:getLocalVar('open') ~= 0
    then
        return
    end

    local assault  = instance:getAssault()
    local levelCap = instance:getLevelCap()

    -- A run below the suggested level gives no unappraised item.
    if levelCap == 0 or levelCap >= assault.suggestedLevel then
        -- Rolled once. Whoever opens the box with room for it gets the same item.
        if npc:getLocalVar('UnappraisedItem') == 0 then
            local rolled = utils.selectFromLootGroups(player, assault.appraisal)
            npc:setLocalVar('UnappraisedItem', rolled[1] and rolled[1].itemId or 0)
        end

        local itemId = npc:getLocalVar('UnappraisedItem')
        if itemId ~= 0 then
            local text = zones[player:getZoneID()].text

            if player:getFreeSlotsCount() == 0 then
                player:messageSpecial(text.ITEM_CANNOT_BE_OBTAINED, itemId)
                return
            end

            player:addItem({ id = itemId, appraisal = assault.mission })

            for _, member in pairs(instance:getChars()) do
                member:messageName(text.PLAYER_OBTAINS_ITEM, player, itemId)
            end
        end
    end

    npc:entityAnimationPacket(xi.animationString.OPEN_CRATE_GLOW)
    npc:setLocalVar('open', 1)
    npc:setUntargetable(true)

    npc:timer(15000, function(npcArg)
        npcArg:entityAnimationPacket(xi.animationString.STATUS_DISAPPEAR)
    end)

    npc:timer(16000, function(npcArg)
        npcArg:setStatus(xi.status.DISAPPEAR)
    end)

    for _, entry in ipairs(utils.selectFromLootGroups(player, assault.bonus)) do
        player:addTreasure(entry.itemId, npc)
    end
end
