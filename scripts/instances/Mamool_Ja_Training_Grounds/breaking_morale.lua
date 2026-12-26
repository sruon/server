-----------------------------------
-- Assault: Breaking Morale
-- !instance 66 breaking_morale
-- Objective: Steal the supplies
-- https://ffxiclopedia.fandom.com/wiki/Breaking_Morale
--
-- Eight crates hold what the families of the recruits sent them, and Quhaaja wants it.
-- A trainer who sees someone puts them in the pit, and what they carried goes back. The liquid there hides them.
-- Quhaaja ends it as soon as there is one.
-- TODO: Opening a crate takes the disguise off (BG Wiki). The server lets nobody in a costume talk, so players have to take it off first.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

local events = { liquid = 103, caught = 104, delivers = 105, givesUp = 106 }

local seesFrom = 15 -- Capture needed

-- In the order of the crates. The third is from the capture, the others from the wikis. Capture needed for which is where.
local supplies =
{
    xi.item.WILD_RABBIT_TAIL,
    xi.item.BETTA,
    xi.item.DIVINATION_SPHERE,
    xi.item.GOBLIN_DIE,
    xi.item.GILT_GLASSES,
    xi.item.SOILED_LETTER,
    xi.item.PIECE_OF_ATTOHWA_GINSENG,
    xi.item.MAMOOL_JA_COLLAR,
}

local function getCrateItem(npc)
    return supplies[npc:getID() - ID.npc.SUPPLIES_CRATE + 1]
end

-- Returns how many they had.
local function takeSupplies(player)
    local taken = {}
    for _, item in ipairs(supplies) do
        if player:hasItem(item, xi.inv.TEMP_ITEMS) then
            player:delItem(item, 1, xi.inv.TEMP_ITEMS)
            table.insert(taken, item)
        end
    end

    return taken
end

function content:onCreated(instance, leader)
    instance:getData().delivered = 0
end

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Mamool_Ja_Trainer' then
        mob:setMobMod(xi.mobMod.NO_AGGRO, 1)
    end
end

function content:onTick(instance, elapsed)
    for _, player in pairs(instance:getChars()) do
        if
            player:isAlive() and
            player:getLocalVar('isCaught') == 0 and
            not player:hasStatusEffect(xi.effect.ILLUSION)
        then
            for _, trainer in ipairs(self:findAll(instance, 'Mamool_Ja_Trainer')) do
                if
                    trainer:isAlive() and
                    trainer:checkDistance(player) < seesFrom and
                    trainer:isFacing(player) and
                    trainer:canSee(player)
                then
                    player:setLocalVar('isCaught', 1)
                    trainer:showText(trainer, ID.text.TRAINER_SPOTS)
                    player:timer(3000, function(playerArg)
                        playerArg:startEvent(events.caught)
                    end)

                    break
                end
            end
        end
    end
end

function content:onTrigger(player, npc)
    local data = npc:getInstance():getData()
    local name = npc:getName()

    if name == 'Supplies_Crate' then
        if
            npc:getLocalVar('open') == 0 and
            self:giveTempItem(player, getCrateItem(npc))
        then
            npc:setLocalVar('open', 1)
            npc:entityAnimationPacket(xi.animationString.OPEN_CRATE_GLOW)
            npc:timer(15000, function(npcArg)
                if npcArg:getLocalVar('open') == 1 then
                    npcArg:setStatus(xi.status.DISAPPEAR)
                end
            end)
        end
    elseif name == 'Viscous_Liquid' then
        player:startEvent(events.liquid)
    elseif name == 'Quhaaja' then
        for _, item in ipairs(supplies) do
            if player:hasItem(item, xi.inv.TEMP_ITEMS) then
                player:startEvent(events.delivers)
                return
            end
        end

        if npc:getInstance():completed() then
            npc:showText(npc, ID.text.QUHAAJA_OFFSET + 3)
        elseif data.delivered > 0 then
            player:startEvent(events.givesUp)
        else
            npc:showText(npc, ID.text.QUHAAJA_OFFSET)
        end
    end
end

function content:onEventUpdate(player, csid, option, npc)
    if csid == events.caught then
        return self:warpTo(player, 'pit')
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()
    local data     = instance:getData()

    if csid == events.liquid and option == 1 then
        player:timer(100, function(playerArg)
            playerArg:addStatusEffect(xi.effect.ILLUSION, { power = 1600, duration = 900, origin = playerArg, subPower = 28 })
        end)

        player:messageText(player, ID.text.VISCOUS_LIQUID_OFFSET + 3)
    elseif csid == events.caught then
        player:setLocalVar('isCaught', 0)
        player:messageSpecial(ID.text.TRAINER_WARPED)

        local taken = takeSupplies(player)
        if #taken > 0 then
            player:messageSpecial(ID.text.SUPPLIES_MISSING)

            for _, crate in ipairs(self:findAll(instance, 'Supplies_Crate')) do
                if utils.contains(getCrateItem(crate), taken) then
                    crate:setLocalVar('open', 0)
                    crate:setStatus(xi.status.NORMAL)
                end
            end
        end
    elseif csid == events.delivers and not instance:completed() then
        data.delivered = data.delivered + #takeSupplies(player)
        npc:showText(npc, ID.text.QUHAAJA_OFFSET + 1)

        if data.delivered == #supplies then
            instance:complete()
        end
    elseif csid == events.givesUp and option == 1 and data.delivered > 0 then
        npc:showText(npc, ID.text.QUHAAJA_OFFSET + 2, data.delivered)
        instance:complete()
    end
end

function content:getPoints(instance)
    return math.floor((2400 + 200 * instance:getData().delivered) / 3)
end

return content
