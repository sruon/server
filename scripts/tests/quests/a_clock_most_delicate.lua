-----------------------------------
-- A Clock Most Delicate (Jeuno, Quest ID: 2)
-- Requires Jeuno fame 5
--
-- Source: https://wiki.ffo.jp/html/11566.html
-----------------------------------

describe('Quest: A Clock Most Delicate', function()
    ---@type CClientEntityPair
    local player

    -- Jeuno fame is half the sum of the three nations' fame.
    local function setJeunoFamePerNation(points)
        player:setFame(xi.fameArea.SANDORIA, points)
        player:setFame(xi.fameArea.BASTOK, points)
        player:setFame(xi.fameArea.WINDURST, points)
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.UPPER_JEUNO })

        -- Keep the expansion intro cutscenes from playing on zone-in.
        player:addMission(xi.mission.log_id.ASA, xi.mission.id.asa.BURGEONING_DREAD)
        player:addMission(xi.mission.log_id.ACP, xi.mission.id.acp.A_CRYSTALLINE_PROPHECY_FIN)
        player:addMission(xi.mission.log_id.ROV, xi.mission.id.rov.A_RHAPSODY_FOR_THE_AGES)
        player:addMission(xi.mission.log_id.SOA, xi.mission.id.soa.ABOMINATION)
    end)

    it('does not start below Jeuno fame 5', function()
        setJeunoFamePerNation(216)
        assert(player:getFameLevel(xi.fameArea.JEUNO) == 4)

        -- Event 114 is Collet's default dialogue.
        player.entities:gotoAndTrigger('Collet', { eventId = 114 })
    end)

    it('starts at Jeuno fame 5', function()
        setJeunoFamePerNation(217)
        assert(player:getFameLevel(xi.fameArea.JEUNO) == 5)

        player.entities:gotoAndTrigger('Collet', { eventId = 112 })
    end)
end)
