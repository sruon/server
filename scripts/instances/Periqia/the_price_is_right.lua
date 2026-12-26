-----------------------------------
-- Assault: The Price is Right
-- !instance 56 the_price_is_right
-- Objective: Assassinate King Goldemar
-- https://wiki.ffo.jp/html/8596.html
--
-- His weapons lie around him. While he is losing HP he offers them one after the other, in no fixed order, and each joins him.
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------
local content = InstanceAssault:new()

content.steps =
{
    { name = 'goldemar' },
}

local offers =
{
    daggers = ID.text.GOLDEMAR_OFFSET + 1,
    axe     = ID.text.GOLDEMAR_OFFSET + 2,
    rod     = ID.text.GOLDEMAR_OFFSET + 3,
    staves  = ID.text.GOLDEMAR_OFFSET + 4,
    shields = ID.text.GOLDEMAR_OFFSET + 5,
}

local firstOfferAt = 90 -- Percent. Capture needed.
local offersEach   = 12
local pause        = 90 -- They were 106 to 158 seconds apart in the capture.
local daggersDelay = 80

function content:onCreated(instance, leader)
    instance:getData().offers = utils.shuffle({ 'daggers', 'axe', 'rod', 'staves', 'shields' })
end

function content:onMobSpawn(instance, mob)
    local name = mob:getName()
    if name == 'King_Goldemar' then
        mob:addListener('ENGAGE', 'GOLDEMAR_GREETS', function(mobArg)
            if mobArg:getLocalVar('hasGreeted') == 0 then
                mobArg:setLocalVar('hasGreeted', 1)
                mobArg:showText(mobArg, ID.text.GOLDEMAR_OFFSET)
            end
        end)
    elseif name == 'Magic_Shields' then
        mob:setAutoAttackEnabled(false)
    elseif name == 'Bloody_Daggers' then
        mob:setDelay(daggersDelay)
    elseif name == 'Cursed_Axe' then
        mob:setMod(xi.mod.CRITHITRATE, 100)
    end
end

function content:onTick(instance, elapsed)
    local data     = instance:getData()
    local goldemar = self:findAll(instance, 'King_Goldemar')[1]
    local target   = goldemar:isAlive() and goldemar:getTarget()
    if
        not target or
        data.isSoldOut or
        elapsed < (data.nextOffer or 0)
    then
        return
    end

    local sold = data.sold or 0
    if sold == #data.offers then
        data.isSoldOut = true
        goldemar:showText(goldemar, ID.text.GOLDEMAR_OFFSET + 6)
    elseif goldemar:getHPP() <= firstOfferAt - sold * offersEach then
        local offer = data.offers[sold + 1]
        data.sold      = sold + 1
        data.nextOffer = elapsed + pause
        goldemar:showText(goldemar, offers[offer])

        for _, weaponId in ipairs(instance:spawnGroup(offer)) do
            GetMobByID(weaponId, instance):updateEnmity(target)
        end
    end
end

function content:onMobDefeated(instance, mob)
    if mob:getName() == 'King_Goldemar' then
        mob:showText(mob, ID.text.GOLDEMAR_OFFSET + 8)
    end
end

return content
