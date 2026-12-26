-----------------------------------
-- Omen: the charges
--
-- The side objectives of a floor. They come up when the first of its mobs is on to someone, and have a time of their own.
-- Everything here is from captures of runs with 1, 3, 4, 6 and 15 players, except where it says otherwise.
-----------------------------------
local ID = zones[xi.zone.REISENJIMA_HENGE]
-----------------------------------

local charges = {}

-- What a message says about a charge.
local state =
{
    TO_DO  = 0,
    DONE   = 1,
    FAILED = 2,
    SO_FAR = 3,
}

-- In the order in which they are listed.
-- perPlayer   How many of them for each player, up to a full party.
-- least       Or one hit of at least this much. The message for a hit that falls short is `best`.
local kinds =
{
    { name = 'skillchain',     message = ID.text.CHARGE_SKILLCHAINS,   perPlayer = 1 },
    { name = 'critical',       message = ID.text.CHARGE_CRITICAL_HITS, perPlayer = 3 },
    { name = 'foe',            message = ID.text.CHARGE_FOES,          perPlayer = 1 },
    { name = 'spell',          message = ID.text.CHARGE_SPELLS,        perPlayer = 3 },
    { name = 'ability',        message = ID.text.CHARGE_ABILITIES,     perPlayer = 2 },
    { name = 'physicalSkill',  message = ID.text.CHARGE_PHYSICAL_WS,   perPlayer = 3 },
    { name = 'elementalSkill', message = ID.text.CHARGE_ELEMENTAL_WS,  perPlayer = 3 },
    { name = 'weaponSkill',    message = ID.text.CHARGE_WEAPON_SKILLS, perPlayer = 5 },
    { name = 'burst',          message = ID.text.CHARGE_MAGIC_BURSTS,  perPlayer = 3 },
    { name = 'autoAttack',     message = ID.text.CHARGE_AUTO_ATTACK,   least = 2000,  best = ID.text.BEST_AUTO_ATTACK },
    { name = 'skillDamage',    message = ID.text.CHARGE_WS_DAMAGE,     least = 30000, best = ID.text.BEST_WS_DAMAGE },
    { name = 'magicDamage',    message = ID.text.CHARGE_MAGIC_DAMAGE,  least = 15000, best = ID.text.BEST_MAGIC_DAMAGE },
    { name = 'burstDamage',    message = ID.text.CHARGE_BURST_DAMAGE,  least = 30000, best = ID.text.BEST_BURST_DAMAGE },
    { name = 'cure',           message = ID.text.CHARGE_CURES,         times = 10 },
}

local cureAmount  = 500
local partySize   = 6
local reminder    = 60
local countdownAt = set{ 60, 30, 20, 10, 5, 4, 3, 2, 1 }

local cureMessages  = set{ xi.msg.basic.MAGIC_RECOVERS_HP, xi.msg.basic.RECOVERS_HP, xi.msg.basic.SELF_HEAL_SECONDARY, xi.msg.basic.JA_RECOVERS_HP }
local burstMessages = set{ xi.msg.basic.MAGIC_BURST_DAMAGE, xi.msg.basic.MAGIC_BURST_TARGET_TAKES_NUMBER_POINTS_DAMAGE }
local missMessages  = set{ xi.msg.basic.JA_MISS, xi.msg.basic.JA_MISS_2 }

local function tellAll(instance, ...)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(...)
    end
end

local function announce(instance, charge, now, amount)
    if charge.kind.times then
        tellAll(instance, charge.kind.message, charge.number, cureAmount, now == state.SO_FAR and amount or charge.target, now)
        return
    end

    local message = now == state.SO_FAR and charge.kind.best or charge.kind.message
    tellAll(instance, message, charge.number, now == state.SO_FAR and amount or charge.target, 0, now)
end

local function listOpen(instance)
    for _, charge in ipairs(instance:getData().charges.open) do
        announce(instance, charge, state.TO_DO)
    end
end

-- For a floor that has this many. They replace those of the last one. onDone is called for each that is done.
charges.prepare = function(instance, amount, seconds, onDone)
    instance:getData().charges = { amount = amount, seconds = seconds, onDone = onDone, open = {}, hasBegun = false }
end

-- A few of the kinds at random, for everyone who is here now.
local function pick(instance, amount)
    local picked = {}
    for index = 1, #kinds do
        table.insert(picked, index)
    end

    picked = { unpack(utils.shuffle(picked), 1, amount) }
    table.sort(picked)

    local size = math.min(#instance:getChars(), partySize)
    local open = {}
    for number, index in ipairs(picked) do
        local kind = kinds[index]
        table.insert(open, {
            number = number,
            kind   = kind,
            target = kind.times or kind.least or kind.perPlayer * size,
            done   = 0,
        })
    end

    return open
end

charges.begin = function(instance)
    local current = instance:getData().charges
    if current.hasBegun or current.amount == 0 then
        return
    end

    current.hasBegun = true
    current.open     = pick(instance, current.amount)
    current.timeLeft = current.seconds
    tellAll(instance, ID.text.FOLLOW_THE_LIGHT, current.seconds)
    listOpen(instance)
end

-- Every second.
charges.tick = function(instance)
    local current = instance:getData().charges
    if #current.open == 0 then
        return
    end

    current.timeLeft = current.timeLeft - 1

    if current.timeLeft <= 0 then
        for _, charge in ipairs(current.open) do
            announce(instance, charge, state.FAILED)
        end

        current.open = {}
        return
    end

    if countdownAt[current.timeLeft] then
        tellAll(instance, ID.text.CARRY_OUT_YOUR_CHARGE, current.timeLeft)
    end

    if (current.seconds - current.timeLeft) % reminder == 0 then
        listOpen(instance)
    end
end

-- Someone did one of these, or hit for this much.
local function count(instance, name, amount)
    local current = instance:getData().charges
    for index, charge in ipairs(current.open) do
        if charge.kind.name == name then
            local soFar = charge.kind.least and amount or charge.done + 1
            if soFar <= charge.done then
                return
            end

            charge.done = soFar
            if soFar < charge.target then
                announce(instance, charge, state.SO_FAR, soFar)
                return
            end

            table.remove(current.open, index)
            announce(instance, charge, state.DONE)
            tellAll(instance, ID.text.FAINT_LIGHT)
            current.onDone()
            return
        end
    end
end

-- What the last action took from a mob. HP it no longer had does not count, says the FFO wiki.
local function takeHits(mob)
    local hits = mob:getData().hits or {}
    mob:getData().hits = {}

    return hits
end

-- Counts what players and their alter egos do to a mob.
charges.watchMob = function(mob)
    mob:addListener('ENGAGE', 'OMEN_ENGAGE', function(mobArg)
        charges.begin(mobArg:getInstance())
    end)

    mob:addListener('DEATH', 'OMEN_DEATH', function(mobArg)
        count(mobArg:getInstance(), 'foe')
    end)

    mob:addListener('CRITICAL_TAKE', 'OMEN_CRITICAL', function(mobArg, attacker)
        count(mobArg:getInstance(), 'critical')
    end)

    mob:addListener('TAKE_DAMAGE', 'OMEN_DAMAGE', function(mobArg, amount, attacker)
        local hits = mobArg:getData().hits or {}
        table.insert(hits, math.min(amount, mobArg:getHP()))
        mobArg:getData().hits = hits
    end)

    mob:addListener('ATTACKED', 'OMEN_ATTACKED', function(mobArg, attacker, action)
        local total = 0
        for _, hit in ipairs(takeHits(mobArg)) do
            total = total + hit
        end

        if total > 0 then
            count(mobArg:getInstance(), 'autoAttack', total)
        end
    end)

    mob:addListener('WEAPONSKILL_TAKE', 'OMEN_WEAPONSKILL', function(attacker, mobArg, skill, tp, action)
        local instance = mobArg:getInstance()
        local damage   = takeHits(mobArg)[1] or 0
        if
            attacker:isMob() or
            action:getPrimaryTargetID() ~= mobArg:getID()
        then
            return
        end

        count(instance, 'weaponSkill')
        -- An alter ego's has no element here.
        count(instance, skill.isElemental and skill:isElemental() and 'elementalSkill' or 'physicalSkill')
        count(instance, 'skillDamage', damage)

        -- The effect counts the links. It starts over with a weapon skill that makes none.
        local chain = mobArg:getStatusEffect(xi.effect.SKILLCHAIN)
        if chain and chain:getSubPower() > 0 then
            count(instance, 'skillchain')
        end
    end)

    mob:addListener('MAGIC_TAKE', 'OMEN_MAGIC', function(mobArg, caster, spell, action)
        local instance = mobArg:getInstance()
        local damage   = takeHits(mobArg)[1] or 0
        if
            caster:isMob() or
            action:getPrimaryTargetID() ~= mobArg:getID()
        then
            return
        end

        count(instance, 'spell')

        if burstMessages[action:getMsg(mobArg:getID())] then
            count(instance, 'burst')
            count(instance, 'burstDamage', damage)
        elseif damage > 0 then
            count(instance, 'magicDamage', damage)
        end
    end)

    mob:addListener('ABILITY_TAKE', 'OMEN_ABILITY', function(user, mobArg, ability, action)
        takeHits(mobArg)

        if
            not user:isMob() and
            action:getPrimaryTargetID() == mobArg:getID() and
            not missMessages[action:getMsg(mobArg:getID())]
        then
            count(mobArg:getInstance(), 'ability')
        end
    end)
end

-- Counts what heals a player.
charges.watchPlayer = function(player)
    local function onHealed(playerArg, action)
        local instance = playerArg:getInstance()
        if
            instance and
            cureMessages[action:getMsg(playerArg:getID())] and
            action:getParam(playerArg:getID()) >= cureAmount
        then
            count(instance, 'cure')
        end
    end

    player:removeListener('OMEN_CURE_MAGIC')
    player:removeListener('OMEN_CURE_ABILITY')

    player:addListener('MAGIC_TAKE', 'OMEN_CURE_MAGIC', function(playerArg, caster, spell, action)
        onHealed(playerArg, action)
    end)

    player:addListener('ABILITY_TAKE', 'OMEN_CURE_ABILITY', function(user, playerArg, ability, action)
        onHealed(playerArg, action)
    end)
end

return charges
