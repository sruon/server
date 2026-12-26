-----------------------------------
-- Assault: Wake the Puppet
-- !instance 56 wake_the_puppet
-- Objective: Retrieve the Mark-IIs
-- https://www.bg-wiki.com/ffxi/Wake_the_Puppet
--
-- Six automatons only understand gestures. /salute wakes one up, /clap has it come, /hurray turns its battle mode on or off, and
-- /goodbye shuts it down. Wights show up when one wakes. It counts when it is shut down next to Adeeha, and four are enough.
-- One that is not fighting gets stuck in a gesture of its own at times, until its master gives the right one back.
-- TODO: The places of two of the six. Only four were in the capture.
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------
local content = InstanceAssault:new()

local askEvent    = 200
local enough      = 4
local hears       = 10
local nearAdeeha  = 8
local wightsEach  = 5  -- Capture needed
local stuckChance = 3  -- Percent each second. Capture needed.

local maymun =
{
    AWAITS     = ID.text.MAYMUN_OFFSET,
    SHUTS_DOWN = ID.text.MAYMUN_OFFSET + 1,
    FIGHTS     = ID.text.MAYMUN_OFFSET + 2,
    STOPS      = ID.text.MAYMUN_OFFSET + 3,
    IS_FINE    = ID.text.MAYMUN_OFFSET + 17,
    DENIES     = ID.text.MAYMUN_OFFSET + 18,
}

-- What it does when it is stuck, what helps, and what it says.
local gestures =
{
    { shows = xi.emote.BOW,     needs = xi.emote.KNEEL,   says = ID.text.MAYMUN_OFFSET + 7 },
    { shows = xi.emote.POINT,   needs = xi.emote.NO,      says = ID.text.MAYMUN_OFFSET + 13 },
    { shows = xi.emote.WAVE,    needs = xi.emote.WELCOME, says = ID.text.MAYMUN_OFFSET + 4 },
    { shows = xi.emote.DANCE1,  needs = xi.emote.JOY,     says = ID.text.MAYMUN_OFFSET + 12 },
    { shows = xi.emote.BLUSH,   needs = xi.emote.DOZE,    says = ID.text.MAYMUN_OFFSET + 16 },
    { shows = xi.emote.SALUTE,  needs = xi.emote.PRAISE,  says = ID.text.MAYMUN_OFFSET + 6 },
    { shows = xi.emote.JOY,     needs = xi.emote.SMILE,   says = ID.text.MAYMUN_OFFSET + 9 },
    { shows = xi.emote.STAGGER, needs = xi.emote.SLAP,    says = ID.text.MAYMUN_OFFSET + 8 },
    { shows = xi.emote.SHOCKED, needs = xi.emote.COMFORT, says = ID.text.MAYMUN_OFFSET + 14 },
    { shows = xi.emote.PRAISE,  needs = xi.emote.BLUSH,   says = ID.text.MAYMUN_OFFSET + 11 },
    { shows = xi.emote.CLAP,    needs = xi.emote.ANGRY,   says = ID.text.MAYMUN_OFFSET + 5 },
    { shows = xi.emote.CHEER,   needs = xi.emote.PSYCH,   says = ID.text.MAYMUN_OFFSET + 15 },
}

local function isMaymun(entity)
    return string.find(entity:getName(), '^Maymun_') ~= nil
end

-- A sleeping one is an NPC to everybody.
local function sleep(mob)
    mob:setAutoAttackEnabled(false)
    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    mob:setAnimation(xi.animation.HEALING)
end

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.puppets   = {}
    data.retrieved = 0
end

function content:onMobSpawn(instance, mob)
    if isMaymun(mob) then
        mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
        sleep(mob)
    end
end

local function getPuppetOf(instance, player)
    for puppetId, state in pairs(instance:getData().puppets) do
        if state.master == player:getID() then
            return GetMobByID(puppetId, instance), state
        end
    end
end

local function wakeUp(instance, player, puppet)
    local data = instance:getData()
    data.puppets[puppet:getID()] = { master = player:getID() }

    puppet:setAutoAttackEnabled(true)
    puppet:setMobMod(xi.mobMod.NO_MOVE, 0)
    puppet:setAnimation(xi.animation.NONE)
    puppet:showText(puppet, maymun.AWAITS)

    for _, wightId in ipairs(instance:spawnGroup('wights', wightsEach)) do
        GetMobByID(wightId, instance):setMobMod(xi.mobMod.NO_AGGRO, 1)
    end
end

function content:onEmote(player, emote, target)
    local instance      = player:getInstance()
    local data          = instance:getData()
    local puppet, state = getPuppetOf(instance, player)

    if not puppet then
        if
            emote == xi.emote.SALUTE and
            target and
            isMaymun(target) and
            target:isAlive() and
            target:getLocalVar('isRetrieved') == 0 and
            not data.puppets[target:getID()] and
            target:checkDistance(player) < hears
        then
            wakeUp(instance, player, target)
        end

        return
    end

    if puppet:checkDistance(player) > hears then
        return
    end

    if state.gesture then
        if emote == state.gesture.needs then
            state.gesture = nil
            puppet:showText(puppet, maymun.IS_FINE)
        end
    elseif emote == xi.emote.HURRAY then
        state.fights = not state.fights
        puppet:showText(puppet, state.fights and maymun.FIGHTS or maymun.STOPS)
    elseif state.fights then
        puppet:showText(puppet, maymun.DENIES)
    elseif emote == xi.emote.CLAP then
        state.goesTo = player:getPos()
    elseif emote == xi.emote.GOODBYE then
        data.puppets[puppet:getID()] = nil
        puppet:showText(puppet, maymun.SHUTS_DOWN)
        puppet:disengage()
        sleep(puppet)

        if puppet:checkDistance(self:findAll(instance, 'Adeeha')[1]) < nearAdeeha then
            data.retrieved = data.retrieved + 1
            puppet:setLocalVar('isRetrieved', 1)
            puppet:setUnkillable(true)

            if data.retrieved == enough then
                instance:complete()
            end
        end
    end
end

function content:onTick(instance, elapsed)
    local data   = instance:getData()
    local wights = self:findAll(instance, 'Wight')

    for puppetId, state in pairs(data.puppets) do
        local puppet = GetMobByID(puppetId, instance)

        for _, wight in ipairs(wights) do
            if wight:isAlive() and wight:checkDistance(puppet) < hears then
                if not wight:isEngaged() then
                    wight:updateEnmity(puppet)
                end

                if state.fights and not puppet:isEngaged() then
                    puppet:engage(wight:getTargID())
                end
            end
        end

        if not puppet:isEngaged() then
            if state.gesture then
                puppet:clearPath()
                if elapsed % 5 == 0 then
                    puppet:sendEmote(puppet, state.gesture.shows, xi.emoteMode.MOTION, false)
                end
            elseif state.goesTo then
                puppet:pathTo(state.goesTo.x, state.goesTo.y, state.goesTo.z, xi.path.flag.SCRIPT)
                if puppet:checkDistance(state.goesTo) < 2 then
                    state.goesTo = nil
                end

                if math.randomInt(1, 100) <= stuckChance then
                    state.gesture = utils.randomEntry(gestures)
                    puppet:showText(puppet, state.gesture.says)
                end
            end
        end
    end
end

function content:onMobDefeated(instance, mob)
    if isMaymun(mob) then
        instance:getData().puppets[mob:getID()] = nil
    end
end

function content:onTrigger(player, npc)
    if npc:getName() == 'Adeeha' then
        local retrieved = npc:getInstance():getData().retrieved
        player:startEvent(askEvent, retrieved)
    end
end

function content:onEventUpdate(player, csid, option, npc)
    if csid == askEvent then
        player:updateEvent(player:getInstance():getData().retrieved)
    end
end

-- 3,000 for four in the capture.
function content:getPoints(instance)
    return math.floor((1800 + 300 * instance:getData().retrieved) / 3)
end

return content
