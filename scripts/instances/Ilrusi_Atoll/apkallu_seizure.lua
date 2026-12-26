-----------------------------------
-- Assault: Apkallu Seizure
-- !instance 55 apkallu_seizure
-- Objective: Capture the apkallu
-- https://www.bg-wiki.com/ffxi/Apkallu_Seizure
--
-- An apkallu who spots someone stares, and runs off unless they are friendly to it, each time in another way. One who likes someone
-- takes a hamsi from behind. Then it waddles to the professor, as long as someone stays right behind it. The first one is the win.
-- TODO: It also runs from the pugils
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
local content = InstanceAssault:new()

local friendly = { xi.emote.BOW, xi.emote.WELCOME, xi.emote.JOY, xi.emote.LAUGH, xi.emote.WAVE, xi.emote.SMILE }

local text =
{
    CAUGHT    = ID.text.APKALLU_OFFSET,
    STARES    = ID.text.APKALLU_OFFSET + 1,
    RUNS      = ID.text.APKALLU_OFFSET + 2,
    IS_WARY   = ID.text.APKALLU_OFFSET + 3,
    RELAXES   = ID.text.APKALLU_OFFSET + 4,
    LIKES_YOU = ID.text.APKALLU_OFFSET + 6,
    TAKES     = ID.text.APKALLU_OFFSET + 9,
}

-- Seconds and yalms. Capture needed.
local seesFrom    = 10
local staresFor   = 8
local calmFor     = 5
local graceFor    = 5
local staysBehind = 6
local runsFor     = 15
local runSpeed    = 80
local walkSpeed   = 40

function content:onCreated(instance, leader)
    local data = instance:getData()
    data.apkallu = {}
    data.caught  = 0

    for _, npc in ipairs(self:findAll(instance, 'Fairy_Apkallu')) do
        npc:initNpcAi()
        data.apkallu[npc:getID()] = { home = npc:getPos(), calmUntil = 0, likes = {} }
    end

    for index = 1, 5 do
        self:findAll(instance, fmt('qm{}', index))[1]:setPos(utils.randomEntry(instance:getPlaces('fish')))
    end
end

function content:onMobSpawn(instance, mob)
    if mob:getName() == 'Clavauert_B_Chanoix' then
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setAutoAttackEnabled(false)
    end
end

local function runOff(npc, state, elapsed)
    state.stare     = nil
    state.isCaught  = nil
    state.ledAt     = nil
    state.runsUntil = elapsed + runsFor
    npc:showText(npc, text.RUNS)
    npc:setBaseSpeed(runSpeed)
    npc:pathTo(state.home.x + math.randomInt(-15, 15), state.home.y, state.home.z + math.randomInt(-15, 15), bit.bor(xi.path.flag.RUN, xi.path.flag.SCRIPT))
end

local function walkToProfessor(instance, npc, state, elapsed)
    local professor = content:findAll(instance, 'Clavauert_B_Chanoix')[1]
    if npc:checkDistance(professor) < 4 then
        local data = instance:getData()
        data.caught = data.caught + 1
        data.apkallu[npc:getID()] = nil
        npc:clearPath()
        npc:setStatus(xi.status.DISAPPEAR)
        professor:showText(professor, ID.text.CHANOIX_OFFSET + (data.caught == 1 and 0 or 1))

        if data.caught == 1 then
            instance:complete()
        end

        return
    end

    local isLed = false
    for _, player in pairs(instance:getChars()) do
        isLed = isLed or (npc:checkDistance(player) < staysBehind and player:isBehind(npc))
    end

    state.ledAt = isLed and elapsed or state.ledAt or elapsed
    if elapsed - state.ledAt >= graceFor then
        runOff(npc, state, elapsed)
    elseif not npc:isFollowingPath() then
        npc:pathTo(professor:getXPos(), professor:getYPos(), professor:getZPos(), xi.path.flag.SCRIPT)
    end
end

function content:onTick(instance, elapsed)
    for npcId, state in pairs(instance:getData().apkallu) do
        local npc = GetNPCByID(npcId, instance)

        if state.isCaught then
            walkToProfessor(instance, npc, state, elapsed)
        elseif state.runsUntil then
            if elapsed >= state.runsUntil then
                state.runsUntil = nil
                npc:setBaseSpeed(walkSpeed)
                npc:clearPath()
            end
        elseif state.stare then
            if elapsed >= state.stare.endsAt then
                runOff(npc, state, elapsed)
            end
        elseif elapsed >= state.calmUntil then
            for _, player in pairs(instance:getChars()) do
                if
                    player:isAlive() and
                    npc:checkDistance(player) < seesFrom and
                    npc:isFacing(player)
                then
                    npc:clearPath()
                    npc:lookAt(player:getPos())
                    npc:showText(npc, text.STARES)
                    state.stare = { by = player:getID(), endsAt = elapsed + staresFor, seen = {} }
                    break
                end
            end
        end
    end
end

function content:onEmote(player, emote, target)
    local instance = player:getInstance()
    local elapsed  = instance:getTimeLimit() - instance:getTimeLeft()

    for npcId, state in pairs(instance:getData().apkallu) do
        local npc = GetNPCByID(npcId, instance)
        if state.stare and state.stare.by == player:getID() then
            local seen = state.stare.seen
            if not utils.contains(emote, friendly) or utils.contains(emote, seen) then
                npc:showText(npc, text.IS_WARY)
                return
            end

            table.insert(seen, emote)
            state.stare.endsAt = elapsed + staresFor
            if #seen == 1 then
                npc:showText(npc, text.RELAXES)
            else
                npc:showText(npc, text.LIKES_YOU)
                state.likes[player:getID()] = true
                state.stare                 = nil
                state.calmUntil             = elapsed + calmFor
            end

            return
        end
    end
end

function content:onTrigger(player, npc)
    local instance = npc:getInstance()
    local name     = npc:getName()

    if string.find(name, '^qm%d$') then
        if self:giveTempItem(player, xi.item.HAMSI) then
            npc:setPos(utils.randomEntry(instance:getPlaces('fish')))
        end
    elseif name == 'Clavauert_B_Chanoix' then
        npc:showText(npc, ID.text.CHANOIX_OFFSET + math.randomInt(2, 3))
    elseif name == 'Fairy_Apkallu' then
        local state = instance:getData().apkallu[npc:getID()]
        if not state or state.isCaught or state.runsUntil then
            return
        end

        if
            not state.likes[player:getID()] or
            not player:isBehind(npc) or
            not player:hasItem(xi.item.HAMSI, xi.inv.TEMP_ITEMS)
        then
            npc:showText(npc, text.IS_WARY)
            return
        end

        player:delItem(xi.item.HAMSI, 1, xi.inv.TEMP_ITEMS)
        npc:showText(npc, text.TAKES, xi.item.HAMSI)
        npc:showText(npc, text.CAUGHT)
        npc:setBaseSpeed(walkSpeed)
        state.stare    = nil
        state.isCaught = true
    end
end

-- 2,000 for one in the capture.
function content:getPoints(instance)
    return math.floor((1500 + 500 * instance:getData().caught) / 3)
end

return content
