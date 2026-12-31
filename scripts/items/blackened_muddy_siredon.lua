-----------------------------------
-- ID: 5266
-- Item: Blackened Muddy Siredon
-- Item Effect: Temporarily removes Shikaree regain
-----------------------------------
local ID = zones[xi.zone.BONEYARD_GULLY]
-----------------------------------
-- Accept messages by siredon count, for each template the Shikaree spawn from
local messageOffsets =
{
    Shikaree_X   = { ID.text.SHIKAREE_X_OFFSET + 5, ID.text.SHIKAREE_X_OFFSET + 6 },
    Shikaree_X_2 = { ID.text.SHIKAREE_X_OFFSET + 5, ID.text.SHIKAREE_X_OFFSET + 6 },
    Shikaree_Y   = { ID.text.SHIKAREE_Y_OFFSET + 5, ID.text.SHIKAREE_Y_OFFSET + 6 },
    Shikaree_Y_2 = { ID.text.SHIKAREE_Y_OFFSET + 5, ID.text.SHIKAREE_Y_OFFSET + 6 },
    Shikaree_Z   = { ID.text.SHIKAREE_Z_OFFSET + 5 },
    Shikaree_Z_2 = { ID.text.SHIKAREE_Z_OFFSET + 5 },
}

local itemObject = {}

itemObject.onItemCheck = function(target, item, player)
    local result = 0

    if not messageOffsets[target:getTemplateName()] then
        result = xi.msg.basic.ITEM_UNABLE_TO_USE
    elseif target:checkDistance(player) > 10 then
        result = xi.msg.basic.TOO_FAR_AWAY
    end

    return result
end

itemObject.onItemUse = function(target, player)
    local name         = target:getTemplateName()
    local siredonCount = target:getLocalVar('siredonCount')

    -- Shikaree Z rejects the second siredon
    if (name == 'Shikaree_Z' or name == 'Shikaree_Z_2') and siredonCount >= 1 then
        target:messageText(target, ID.text.SHIKAREE_Z_OFFSET + 6) -- SIREDON_REJECT
        return
    end

    -- Determine which accept message to use based on count
    local messages = messageOffsets[name]
    local messageIndex = math.min(siredonCount + 1, #messages)
    local messageOffset = messages[messageIndex]

    -- Display acceptance message
    target:messageText(target, messageOffset)

    -- Increment siredon count
    target:setLocalVar('siredonCount', siredonCount + 1)

    -- Disable regain for 60 seconds (use GetSystemTime for game timing)
    target:setLocalVar('siredonTimer', GetSystemTime() + 60)
    target:setMod(xi.mod.REGAIN, 0)
end

return itemObject
