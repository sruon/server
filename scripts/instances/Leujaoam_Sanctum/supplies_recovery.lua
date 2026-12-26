-----------------------------------
-- Assault: Supplies Recovery
-- !instance 69 supplies_recovery
-- Objective: Retrieve the supplies
-- https://ffxiclopedia.fandom.com/wiki/Supplies_Recovery
--
-- Ten imps carry supplies. Two Immortals hunt them as well, and get those of every imp they touched.
-- Won with more supplies than they have once all imps are down, or with six.
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------
local content = InstanceAssault:new()

local event        = 104
local immortals    = { 'Gasharyad', 'Salimuhl' }
local supplyChance = 80 -- Capture needed. All ten had some in the capture, and the wikis say that some do not.
local enough       = 6

local supplies =
{
    xi.item.KARAKUL_SKIN,
    xi.item.IMPERIAL_WOOTZ_INGOT,
    xi.item.GOLD_INGOT,
    xi.item.HANDFUL_OF_ARMORED_ARROWHEADS,
    xi.item.PICKAXE,
}

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.ours   = 0
    data.theirs = 0
    data.left   = 0
end

function content:onMobSpawn(instance, mob)
    if utils.contains(mob:getName(), immortals) then
        mob:setUnkillable(true)
        mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    end
end

function content:onTrigger(player, npc)
    if npc:getName() ~= 'Kuihlud' then
        return
    end

    local data = npc:getInstance():getData()
    if not data.hasBegun then
        player:startEvent(event)
    else
        npc:showText(npc, ID.text.KUIHLUD_OFFSET + (npc:getInstance():completed() and 2 or 1))
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    local data     = instance:getData()
    if csid ~= event or data.hasBegun then
        return
    end

    data.hasBegun = true
    data.left     = #instance:spawnGroup('imps')

    npc:showText(npc, ID.text.KUIHLUD_OFFSET)

    local gasharyad = self:findAll(instance, 'Gasharyad')[1]
    local salimuhl  = self:findAll(instance, 'Salimuhl')[1]
    gasharyad:showText(gasharyad, ID.text.GASHARYAD_START)
    salimuhl:showText(salimuhl, ID.text.GASHARYAD_START + 1)
end

-- Each goes for the nearest imp.
function content:onTick(instance, elapsed)
    if not instance:getData().hasBegun then
        return
    end

    local imps = self:findAll(instance, 'Imp')
    for _, name in ipairs(immortals) do
        local immortal = self:findAll(instance, name)[1]
        local target   = immortal:getTarget()

        if target then
            if immortal:checkDistance(target) < 5 then
                target:setLocalVar('touched', 1)
            end
        else
            local nearest
            for _, imp in ipairs(imps) do
                if
                    imp:isAlive() and
                    (not nearest or immortal:checkDistance(imp) < immortal:checkDistance(nearest))
                then
                    nearest = imp
                end
            end

            if nearest then
                immortal:engage(nearest:getTargID())
            end
        end
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getName() ~= 'Imp' then
        return
    end

    local data = instance:getData()
    data.left = data.left - 1

    if math.randomInt(1, 100) <= supplyChance then
        if mob:getLocalVar('touched') == 1 then
            data.theirs = data.theirs + 1

            for _, player in pairs(instance:getChars()) do
                player:messageSpecial(ID.text.IMMORTALS_HAVE_SUPPLIES, data.theirs)
            end
        else
            local item = utils.randomEntry(supplies)
            data.ours = data.ours + 1

            for _, player in pairs(instance:getChars()) do
                player:messageSpecial(ID.text.SUPPLIES_FOUND, item)
            end
        end
    end

    if data.ours >= enough then
        instance:complete()
    elseif data.left == 0 then
        if data.ours > data.theirs then
            instance:complete()
        else
            instance:fail()
        end
    end
end

function content:onFail(instance)
    local gasharyad = self:findAll(instance, 'Gasharyad')[1]
    gasharyad:showText(gasharyad, ID.text.IMMORTALS_OFFSET + 2)
end

return content
