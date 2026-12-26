-----------------------------------
-- Salvage : Bhaflau Remnants
-----------------------------------
local ID = zones[xi.zone.BHAFLAU_REMNANTS]
-----------------------------------

local mobTable =
{
    [2] =
    {
        [0] =
        {
            STAGE_START = -- Center 4 Flans
            {
                ID.mob.EMPATHIC_FLAN,
            },
        },
    },
    [3] =
    {
        [1] =
        {
            STAGE_START = -- North West
            {
                ID.mob.TROLL_GEMOLOGIST[4],
                ID.mob.TROLL_SMELTER[8],
                ID.mob.TROLL_CAMEIST[8],
                ID.mob.TROLL_IRONWORKER[9],
                utils.slice(ID.mob.TROLL_ENGRAVER, 7, 9),
            },
        },
        [2] =
        {
            STAGE_START = -- South West
            {
                utils.slice(ID.mob.BLACK_PUDDING, 8, 14),
            },
        },
        [3] =
        {
            STAGE_START = -- North East
            {
                ID.mob.TROLL_CAMEIST[7],
                ID.mob.TROLL_GEMOLOGIST[3],
                ID.mob.TROLL_SMELTER[7],
                ID.mob.TROLL_LAPIDARIST[3],
                utils.slice(ID.mob.TROLL_STONEWORKER, 7, 9),
            },
        },
        [4] =
        {
            STAGE_START = -- South East
            {
                utils.slice(ID.mob.BLACK_PUDDING, 1, 7),
            },
        },
    },
    [4] =
    {
        [1] = --west
        {
            STAGE_START =
            {
                utils.slice(ID.mob.ARCHAIC_GEAR, 27, 36),
                ID.mob.ARCHAIC_CHARIOT[2],
                utils.slice(ID.mob.ARCHAIC_GEARS, 8, 12),
            },
        },
        [2] = --east
        {
            STAGE_START =
            {
                utils.slice(ID.mob.ARCHAIC_GEAR, 17, 26),
                ID.mob.ARCHAIC_CHARIOT[1],
                utils.slice(ID.mob.ARCHAIC_GEARS, 3, 7),
            },
        },
    },
    [5] =
    {
        [1] =
        {
            STAGE_START =
            {
                ID.mob.LONG_BOWED_CHARIOT,
            },
        },
    }
}

local content = InstanceSalvage:new()

function content:onCreated(instance, leader)
    instance:setStage(1)
    instance:setProgress(1)
    xi.salvage.unsealDoors(instance, ID.npc.DOOR_1_0)
end

function content:onFirstEnter(player, instance)
    xi.salvage.instanceRegister(player, xi.item.CAGE_OF_B_REMNANTS_FIREFLIES)
end

-- The exit works once the chariot is down.
function content:onTriggerAreaEnter(player, triggerArea)
    local instance      = player:getInstance()
    local areaID        = triggerArea:getTriggerAreaID()
    local stageComplete = instance:getLocalVar('stageComplete') == instance:getStage()

    if areaID <= 8 then
        if stageComplete then
            player:startOptionalCutscene(199 + areaID, { cs_option = 1 })
        end
    elseif instance:getLocalVar('exitPoint') == areaID then
        if stageComplete then
            player:startOptionalCutscene(208, { cs_option = 1 })
        else
            player:messageSpecial(ID.text.NOTHING_HAPPENS)
        end
    end
end

function content:onEventUpdate(player, csid, option, npc)
    local instance = player:getInstance()

    if instance then
        if csid == 5 then
            local stage = instance:getStage()
            local section = instance:getLocalVar('dormantArea')
            local pos

            if instance:getLocalVar('destination') == 1 then
                pos = ID.pos[stage][section].enter
            else
                pos = ID.pos[stage][section].exit
            end

            player:setPos(unpack(pos))
        end

        if option == 1 and instance:getLocalVar('stageComplete') == instance:getStage() then
            if instance:getLocalVar('transportUser') ~= 0 then
                player:release()
                return
            end

            if csid ~= 4 and csid ~= 208 then
                xi.salvage.onTransportUpdate(player, instance)
            end

            if csid == 200 then
                instance:setStage(2)
                instance:setProgress(0)
                xi.salvage.unsealDoors(instance, ID.npc.DOOR_2_EAST_ENTRANCE)
                xi.salvage.unsealDoors(instance, ID.npc.DOOR_2_WEST_ENTRANCE)
            elseif csid >= 201 and csid <= 204 then
                instance:setStage(3)
                instance:setProgress(csid - 200)
                local doors =
                {
                    ID.npc.DOOR_3_SW_ENTRANCE,
                    ID.npc.DOOR_3_NW_ENTRANCE,
                    ID.npc.DOOR_3_NE_ENTRANCE,
                    ID.npc.DOOR_3_SE_ENTRANCE
                }
                xi.salvage.unsealDoors(instance, doors)
            elseif csid >= 205 and csid <= 206 then
                instance:setStage(4)
                instance:setProgress(csid - 204)
                xi.salvage.unsealDoors(instance, { ID.npc.DOOR_4_EAST_EXIT, ID.npc.DOOR_4_WEST_EXIT })
            elseif csid == 207 then
                instance:setStage(5)
                instance:setProgress(1)
                xi.salvage.unsealDoors(instance, ID.npc.DOOR_5_1)
                instance:setLocalVar('exitPoint', math.randomInt(9, 10))
            end
        end
    end
end

function content:onEventFinish(player, csid, option, npc)
    local instance = player:getInstance()

    if instance then
        if csid == 101 then
            xi.salvage.introduce(player)
        elseif csid == 208 and option == 1 then
            instance:complete()
        end

        if option == 1 and instance:getLocalVar('transportUser') == player:getID() then
            if csid >= 200 and csid <= 207 then
                xi.salvage.teleportGroup(player)
                local group = mobTable[instance:getStage()][instance:getProgress()].STAGE_START

                if group then
                    xi.salvage.spawnGroup(instance, group)
                end
            end
        end
    end
end

return content
