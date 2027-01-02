local packetReader = require('scripts.tests.helpers.packet_reader')

local function doomCounts(player)
    local count = 0
    for _, packet in pairs(player.packets:getIncoming()) do
        if
            packet.type == 0x029 and
            packetReader.readU16(packet.data, 0x18) == xi.msg.basic.DOOM_COUNTER
        then
            count = count + 1
        end
    end

    return count
end

describe('Doom', function()
    it('shows the countdown to the doomed player only', function()
        local doomed    = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        local bystander = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        bystander:setPos(doomed:getXPos(), doomed:getYPos(), doomed:getZPos())

        doomed:addStatusEffect(xi.effect.DOOM, { power = 10, duration = 30, tick = 3, origin = doomed })
        doomed.packets:clear()
        bystander.packets:clear()

        xi.test.world:skipTime(6)

        assert(doomCounts(doomed) > 0, 'The doomed player got no countdown')
        assert(doomCounts(bystander) == 0, string.format('A bystander got %d countdown messages', doomCounts(bystander)))
    end)
end)
