-----------------------------------
-- SOA 2-7-1: Behind the Sluices
-- !instance 259 behind_the_sluices
-----------------------------------
-- TODO: Skillchain properties of the new mob moves
-- TODO: Do the enemies send a "readies" message?
-- TODO: Picking a new target ignores trusts
--
-- BG Wiki:
-- Arciela stays put until a player readies their weapon, then picks her own targets.
-- She buffs herself with Stoneskin, Protect V and Shell V.
-- All four enemies run to a random target for their weapon skills, regardless of hate.
-----------------------------------
local ID = zones[xi.zone.RALA_WATERWAYS_U]
-----------------------------------
local content = Instance:new()

content.steps =
{
    { name = 'enemies' },
}

local enemies = { 'The_Keeper', 'Mistdagger', 'The_Briars' }

-- What an enemy is doing about its next weapon skill.
local wsState =
{
    BUILDING_TP    = 0,
    PICKING_TARGET = 1,
    CLOSING_IN     = 2,
}

function content:canJoin(player)
    return player:getCurrentMission(xi.mission.log_id.SOA) > xi.mission.id.soa.BEHIND_THE_SLUICES or
        player:hasKeyItem(xi.keyItem.WATERWAY_FACILITY_CRANK)
end

function content:canRegister(player)
    return player:getCurrentMission(xi.mission.log_id.SOA) == xi.mission.id.soa.BEHIND_THE_SLUICES and
        player:hasKeyItem(xi.keyItem.WATERWAY_FACILITY_CRANK) and
        player:getMissionStatus(xi.mission.log_id.SOA) == 2
end

function content:onCreated(instance, leader)
    SpawnMob(ID.mob.ARCIELA_BTS, instance)
end

function content:onFirstEnter(player, instance)
    if player:hasKeyItem(xi.keyItem.WATERWAY_FACILITY_CRANK) then
        player:messageSpecial(ID.text.KEYITEM_LOST, xi.keyItem.WATERWAY_FACILITY_CRANK)
        player:delKeyItem(xi.keyItem.WATERWAY_FACILITY_CRANK)
    end
end

function content:onTick(instance, elapsed)
    local arciela = GetMobByID(ID.mob.ARCIELA_BTS, instance)
    if arciela and instance:getLocalVar('FIGHT_STARTED') == 1 then
        xi.ally.startAssist(arciela, xi.ally.ASSIST_RANDOM)
    end

    local players = instance:getChars()

    for _, mob in pairs(instance:getMobs()) do
        local target = mob:getTarget()

        if target and mob:isAlive() and utils.contains(mob:getName(), enemies) then
            local state = mob:getLocalVar('CUSTOM_WS_STATE')

            -- NOTE: Regular weapon skills might get through at low HP.
            if state == wsState.BUILDING_TP and mob:getTP() >= 1000 then
                -- Mistdagger keeps their distance the rest of the time.
                if mob:getName() == 'Mistdagger' then
                    mob:setMobMod(xi.mobMod.HP_STANDBACK, 0)
                end

                mob:setLocalVar('CUSTOM_WS_STATE', wsState.PICKING_TARGET)
            elseif state == wsState.PICKING_TARGET then
                local newTarget = utils.randomEntry(players)
                if newTarget then
                    mob:addEnmity(newTarget, 0, 1800) -- Same VE as Provoke
                    mob:updateTarget()
                    mob:setLocalVar('CUSTOM_WS_STATE', wsState.CLOSING_IN)
                end
            elseif state == wsState.CLOSING_IN and mob:checkDistance(target) < 3 then
                mob:useMobAbility()
                mob:setLocalVar('CUSTOM_WS_STATE', wsState.BUILDING_TP)

                if mob:getName() == 'Mistdagger' then
                    mob:setMobMod(xi.mobMod.HP_STANDBACK, 100)
                end
            end
        end
    end
end

function content:onComplete(instance)
    for _, player in pairs(instance:getChars()) do
        if
            player:getCurrentMission(xi.mission.log_id.SOA) == xi.mission.id.soa.BEHIND_THE_SLUICES and
            player:getMissionStatus(xi.mission.log_id.SOA) == 2
        then
            player:setMissionStatus(xi.mission.log_id.SOA, 3)
        end
    end
end

return content
