-----------------------------------
-- Assault: Saving Private Ryaaf
-- !instance 56 saving_private_ryaaf
-- Objective: Find the survivors
-- https://www.bg-wiki.com/ffxi/Saving_Private_Ryaaf
--
-- Someone in a black cloak sits in each of five cells. Three are the survivors, and two turn out to be undead.
-- There are only five ways they can be spread.
-- Capture needed. This is from the wikis.
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------
local content = InstanceAssault:new()

-- North, east, south, west and the middle, in the order of the cells in the YAML.
local patterns =
{
    { 'Balarahb', 'Rhagmakah', nil, nil, 'Ryaaf' },
    { 'Rhagmakah', nil, nil, 'Ryaaf', 'Balarahb' },
    { 'Ryaaf', 'Balarahb', 'Rhagmakah', nil, nil },
    { nil, nil, 'Ryaaf', 'Balarahb', 'Rhagmakah' },
    { nil, 'Ryaaf', 'Balarahb', 'Rhagmakah', nil },
}

local survivors =
{
    Ryaaf     = { ID.text.RYAAF_OFFSET, ID.text.RYAAF_OFFSET + 4 },
    Rhagmakah = { ID.text.RHAGMAKAH_OFFSET, ID.text.RHAGMAKAH_OFFSET + 3 },
    Balarahb  = { ID.text.BALARAHB_OFFSET, ID.text.BALARAHB_OFFSET + 1 },
}

local seesFrom = 6

function content:onCreated(instance, leader)
    local data    = instance:getData()
    local pattern = utils.randomEntry(patterns)
    local cells   = instance:getPlaces('cells')
    data.found = 0
    data.traps = {}

    for cell = 1, #cells do
        local name = pattern[cell]
        if name then
            self:findAll(instance, name)[1]:setPos(cells[cell])
        else
            table.insert(data.traps, cells[cell])
        end
    end
end

function content:onTick(instance, elapsed)
    local data = instance:getData()
    for index, cell in pairs(data.traps) do
        for _, player in pairs(instance:getChars()) do
            if player:isAlive() and player:checkDistance(cell) < seesFrom then
                local undeadId = instance:spawnGroup('traps', 1)[1]
                local undead   = undeadId and GetMobByID(undeadId, instance)
                if undead then
                    undead:setPos(cell.x, cell.y, cell.z)
                    undead:updateEnmity(player)
                end

                data.traps[index] = nil
                break
            end
        end
    end
end

function content:onTrigger(player, npc)
    local lines = survivors[npc:getName()]
    if not lines or npc:getLocalVar('isFree') == 1 then
        return
    end

    npc:setLocalVar('isFree', 1)
    for _, line in ipairs(lines) do
        npc:showText(npc, line)
    end

    npc:timer(5000, function(npcArg)
        npcArg:setStatus(xi.status.DISAPPEAR)
    end)

    local data = npc:getInstance():getData()
    data.found = data.found + 1
    if data.found == 3 then
        npc:getInstance():complete()
    end
end

return content
