-----------------------------------
-- Sortie: what brings up each chest
-- https://wiki.ffo.jp/html/38599.html
--
-- on           What it hears about, one name or a list of them:
--              kill      { mob, sector, byMagic, byWeaponSkill }
--              gate      { player, name }
--              spell     { player }, for each player a spell lands on
--              bitzer    { player, sector }
-- isDone       Gets a table that is kept for the run, what happened, and what goes with it.
-- temporary    Item for everyone when it is opened.
-- gallimaufry  For everyone when it is opened.
--
-- TODO: Chests B2, B5, C3 to C5 and D2 to D4, Caskets A2, B1 and C1, Coffers B and C, and all of the basement
-----------------------------------
local goals = {}

local function countTo(count, matches)
    return function(state, what, info)
        if matches(info) then
            state.count = (state.count or 0) + 1
        end

        return (state.count or 0) >= count
    end
end

local function isNear(player, npcName, distance)
    for _, npc in pairs(player:getInstance():getNpcs()) do
        if npc:getName() == npcName then
            return player:checkDistance(npc) <= distance
        end
    end

    return false
end

-- Notorious monsters do not count.
local function isSectorEmpty(instance, sector)
    for _, mob in pairs(instance:getMobs()) do
        if
            mob:isAlive() and
            goals.getSector(mob) == sector and
            not goals.notorious[mob:getName()]
        then
            return false
        end
    end

    return true
end

goals.notorious = set{ 'Abject_Obdella', 'Biune_Porxie', 'Cachaemic_Bhoot', 'Demisang_Deleterious' }

local sectorByName = { Abject = 'A', Biune = 'B', Cachaemic = 'C', Demisang = 'D' }

goals.getSector = function(mob)
    return sectorByName[mob:getName():match('^(%a+)_')]
end

local function isMagicKill(info)
    return info.sector == 'A' and info.byMagic
end

local function isWeaponSkillKill(info)
    return info.sector == 'B' and info.byWeaponSkill
end

local jobs = { 'Warrior', 'Monk', 'White_Mage', 'Black_Mage', 'Red_Mage', 'Thief' }

goals.list =
{
    ['Chest_#A1'] =
    {
        on          = 'gate',
        temporary   = xi.item.RAKAZNAR_KEY_A,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            return info.name:match('^Gate_#A') ~= nil
        end,
    },

    ['Chest_#A2'] =
    {
        on          = 'spell',
        temporary   = xi.item.RAKAZNAR_PLATE_A,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            return isNear(info.player, 'Diaphanous_Device_#A', 10)
        end,
    },

    ['Chest_#A3'] =
    {
        on          = 'kill',
        temporary   = xi.item.RAKAZNAR_SHARD_A,
        gallimaufry = 100,
        isDone      = countTo(3, isMagicKill),
    },

    ['Chest_#A4'] =
    {
        on          = 'kill',
        temporary   = xi.item.RAKAZNAR_METAL_A,
        gallimaufry = 100,
        isDone      = countTo(6, isMagicKill),
    },

    ['Chest_#A5'] =
    {
        on          = 'bitzer',
        temporary   = xi.item.RAKAZNAR_SHEET_A,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            for slot = xi.slot.MAIN, xi.slot.BACK do
                if info.player:getEquipID(slot) ~= 0 then
                    return false
                end
            end

            return info.sector == 'A'
        end,
    },

    ['Casket_#A1'] =
    {
        on          = 'kill',
        gallimaufry = 100,
        isDone      = countTo(5, function(info)
            return info.sector == 'A'
        end),
    },

    ['Coffer_#A'] =
    {
        on          = 'kill',
        gallimaufry = 500,
        isDone      = function(state, what, info)
            return info.mob:getName() == 'Abject_Obdella'
        end,
    },

    ['Chest_#B1'] =
    {
        on          = 'gate',
        temporary   = xi.item.RAKAZNAR_KEY_B,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            local number = tonumber(info.name:match('^Gate_#B(%d)'))
            if number then
                local isNext = number == (state.last or 0) + 1
                state.last   = isNext and number or (number == 1 and 1 or 0)
            end

            return state.last == 6
        end,
    },

    ['Chest_#B3'] =
    {
        on          = 'kill',
        temporary   = xi.item.RAKAZNAR_SHARD_B,
        gallimaufry = 100,
        isDone      = countTo(5, isWeaponSkillKill),
    },

    ['Chest_#B4'] =
    {
        on          = 'kill',
        temporary   = xi.item.RAKAZNAR_METAL_B,
        gallimaufry = 100,
        isDone      = countTo(10, isWeaponSkillKill),
    },

    ['Casket_#B2'] =
    {
        on          = 'gate',
        gallimaufry = 100,
        isDone      = function(state, what, info)
            return info.name == 'Locked_Gate_#B'
        end,
    },

    ['Chest_#C1'] =
    {
        on          = { 'gate', 'kill' },
        temporary   = xi.item.RAKAZNAR_KEY_C,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            if what == 'kill' then
                state.isTooLate = state.isTooLate or info.sector == 'C'
                return false
            end

            return not state.isTooLate and (info.name == 'Gate_#C1' or info.name == 'Gate_#C2')
        end,
    },

    ['Chest_#C2'] =
    {
        on          = 'kill',
        temporary   = xi.item.RAKAZNAR_PLATE_C,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            return info.sector == 'C' and isNear(info.mob, 'Diaphanous_Device_#C', 10)
        end,
    },

    ['Casket_#C2'] =
    {
        on          = 'kill',
        gallimaufry = 100,
        isDone      = function(state, what, info)
            return info.sector == 'C' and isSectorEmpty(info.mob:getInstance(), 'C')
        end,
    },

    ['Chest_#D1'] =
    {
        on          = 'gate',
        temporary   = xi.item.RAKAZNAR_KEY_D,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            local number = tonumber(info.name:match('^Gate_#D(%d)'))
            if number then
                state[number] = GetSystemTime()
            end

            return state[1] and state[2] and math.abs(state[1] - state[2]) <= utils.minutes(3)
        end,
    },

    ['Chest_#D5'] =
    {
        on          = 'bitzer',
        temporary   = xi.item.RAKAZNAR_SHEET_D,
        gallimaufry = 100,
        isDone      = function(state, what, info)
            return info.sector == 'D' and isSectorEmpty(info.player:getInstance(), 'D')
        end,
    },

    ['Casket_#D1'] =
    {
        on          = 'kill',
        gallimaufry = 100,
        isDone      = function(state, what, info)
            state[info.mob:getName()] = true

            for _, job in ipairs(jobs) do
                if not state[string.format('Demisang_%s', job)] then
                    return false
                end
            end

            return true
        end,
    },

    ['Casket_#D2'] =
    {
        on          = 'kill',
        gallimaufry = 100,
        isDone      = function(state, what, info)
            if info.sector == 'D' then
                local job    = info.mob:getName():match('^Demisang_(.+)$')
                local isNext = job == jobs[(state.last or 0) + 1]

                state.last = isNext and (state.last or 0) + 1 or (job == jobs[1] and 1 or 0)
            end

            return state.last == #jobs
        end,
    },

    ['Coffer_#D'] =
    {
        on          = 'kill',
        gallimaufry = 500,
        isDone      = function(state, what, info)
            if info.mob:getName() == 'Demisang_Deleterious' then
                state.after = 0
            elseif info.sector == 'D' and state.after then
                state.after = state.after + 1
            end

            return state.after == 3
        end,
    },

    ['Aurum_Coffer'] =
    {
        on          = 'kill',
        gallimaufry = 1000,
        isDone      = function(state, what, info)
            if not goals.notorious[info.mob:getName()] then
                return false
            end

            for _, mob in pairs(info.mob:getInstance():getMobs()) do
                if goals.notorious[mob:getName()] and mob:isAlive() then
                    return false
                end
            end

            return true
        end,
    },
}

return goals
