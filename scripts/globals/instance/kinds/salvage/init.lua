-----------------------------------
-- Instance class: Salvage
-----------------------------------
require('scripts/globals/instance/base')
-----------------------------------

---@class TInstanceSalvage : TInstance
InstanceSalvage = InstanceSalvage or Instance:extend()

function InstanceSalvage:canJoin(player)
    return player:getMainLvl() >= 65 and player:hasKeyItem(xi.keyItem.REMNANTS_PERMIT)
end

function InstanceSalvage:prepare(player, entry)
    local text = zones[player:getZoneID()].text

    for _, member in pairs(player:getAlliance()) do
        if member:checkImbuedItems() then
            local message = member:getID() == player:getID() and text.IMBUED_ITEM or text.MEMBER_IMBUED_ITEM
            player:messageText(player, message, false)

            return false
        end
    end

    return true
end

function InstanceSalvage:onFail(instance)
    xi.salvage.deSpawnStage(instance)
end
