-----------------------------------
-- Assault: Imperial Agent Rescue
-- !instance 66 imperial_agent_rescue
-- Objective: Rescue the agent
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
local content = InstanceAssault:new()

local agentRooms =
{
    { hatch = ID.npc._JUL, x = 183.865, y =  0.682, z = -583.247, rot = 187 },
    { hatch = ID.npc._JUM, x = 268.967, y =  0.884, z = -582.156, rot = 124 },
    { hatch = ID.npc._JUN, x = 219.108, y = -0.174, z = -414.769, rot =  11 },
}

local function openHatch(player, npc)
    local instance = npc:getInstance()

    npc:setAnimation(xi.animation.OPEN_DOOR)
    npc:setUntargetable(true)

    if npc:getID() ~= instance:getLocalVar('brujeelHatch') then
        return
    end

    instance:setLocalVar('brujeelHatch', 0)

    local brujeel = GetNPCByID(ID.npc.BRUJEEL, instance)

    if not brujeel then
        return
    end

    brujeel:entityAnimationPacket(xi.animationString.STATUS_VISIBLE)

    brujeel:timer(2000, function(brujeelArg)
        brujeelArg:setStatus(xi.status.NORMAL)
    end)

    brujeel:timer(7000, function(brujeelArg)
        brujeelArg:messageText(brujeelArg, ID.text.BRUJEEL_TEXT)
    end)

    brujeel:timer(8000, function(brujeelArg)
        brujeelArg:setAnimation(xi.animation.NONE)
    end)

    brujeel:timer(10000, function(brujeelArg)
        brujeelArg:messageText(brujeelArg, ID.text.BRUJEEL_TEXT + 1)
    end)

    brujeel:timer(15000, function(brujeelArg)
        brujeelArg:messageText(brujeelArg, ID.text.BRUJEEL_TEXT + 2)
    end)

    brujeel:timer(18000, function(brujeelArg)
        brujeelArg:messageText(brujeelArg, ID.text.BRUJEEL_TEXT + 3)
    end)

    brujeel:timer(20000, function(brujeelArg)
        brujeelArg:independentAnimation(brujeelArg, xi.magic.spell.WARP, 0)
    end)

    brujeel:timer(24000, function(brujeelArg)
        brujeelArg:messageText(brujeelArg, ID.text.BRUJEEL_TEXT + 4)
    end)

    brujeel:timer(25000, function(brujeelArg)
        brujeelArg:messageText(brujeelArg, ID.text.BRUJEEL_TEXT + 5)
    end)

    brujeel:timer(31000, function(brujeelArg)
        brujeelArg:setStatus(xi.status.CUTSCENE_ONLY)
        instance:complete()
    end)
end

-- Brujeel is behind one of the three hatches.
function content:onCreated(instance, leader)
    local agentRoom = utils.randomEntry(agentRooms)
    instance:setLocalVar('brujeelHatch', agentRoom.hatch)

    local brujeel = GetNPCByID(ID.npc.BRUJEEL, instance)
    if brujeel then
        brujeel:setPos(agentRoom.x, agentRoom.y, agentRoom.z, agentRoom.rot)
    end

    for _, room in ipairs(agentRooms) do
        local hatch = GetNPCByID(room.hatch, instance)
        if hatch then
            hatch:addListener('ON_TRIGGER', 'AGENT_HATCH', openHatch)
        end
    end
end

return content
