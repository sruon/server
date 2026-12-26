-----------------------------------
-- Assault: Evade and Escape
-- !instance 63 evade_and_escape
-- Objective: Discover alternate route
-- https://wiki.ffo.jp/html/7636.html
--
-- Three switches are somewhere in the caves, and stay lit for a while. Won when all of them are lit.
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------
local content = InstanceAssault:new()

local staysLit = 300
local light    = { OFF = 4, ON = 5 }

function content:onCreated(instance, leader)
    self:scatter(instance, 'Switch', 'switches')
end

function content:onTick(instance, elapsed)
    for _, switch in ipairs(self:findAll(instance, 'Switch')) do
        local left = switch:getLocalVar('litFor')
        if left > 0 then
            switch:setLocalVar('litFor', left - 1)
            if left == 1 then
                switch:setAnimationSub(light.OFF)
            end
        end
    end
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Switch' then
        return
    end

    local instance = npc:getInstance()
    if instance:completed() then
        player:messageSpecial(ID.text.SWITCH_OFFSET + 3)
        return
    end

    npc:setLocalVar('litFor', staysLit)
    npc:setAnimationSub(light.ON)

    for _, switch in ipairs(self:findAll(instance, 'Switch')) do
        if switch:getLocalVar('litFor') == 0 then
            player:messageSpecial(ID.text.SWITCH_OFFSET)
            return
        end
    end

    player:messageSpecial(ID.text.SWITCH_OFFSET + 3)
    instance:complete()
end

return content
