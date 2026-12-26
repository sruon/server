-----------------------------------
-- Sandworm, the NM that roams the Shadowreign areas
--
-- Doomvoid swallows everyone it hits. They land in the arena of that front, and the Sandworm leaves.
-- From ten captured runs: the events, where players land and leave to, and that the Sandworm leaves instead of dying.
-- Meriphataud was not captured. Its event says "The sandworm swallows you whole!" like the others, and the wikis agree on its arena.
-----------------------------------
xi = xi or {}
xi.sandworm = xi.sandworm or {}

local doomvoid =
{
    [xi.zone.EAST_RONFAURE_S        ] = { event = 264, arena = xi.zone.EVERBLOOM_HOLLOW   },
    [xi.zone.BATALLIA_DOWNS_S       ] = { event = 203, arena = xi.zone.EVERBLOOM_HOLLOW   },
    [xi.zone.NORTH_GUSTABERG_S      ] = { event = 202, arena = xi.zone.RUHOTZ_SILVERMINES },
    [xi.zone.ROLANBERRY_FIELDS_S    ] = { event = 264, arena = xi.zone.RUHOTZ_SILVERMINES },
    [xi.zone.WEST_SARUTABARUTA_S    ] = { event = 264, arena = xi.zone.GHOYUS_REVERIE     },
    [xi.zone.MERIPHATAUD_MOUNTAINS_S] = { event = 264, arena = xi.zone.GHOYUS_REVERIE     },
    [xi.zone.SAUROMUGUE_CHAMPAIGN_S ] = { event = 264, arena = xi.zone.GHOYUS_REVERIE     },
}

xi.sandworm.onMobInitialize = function(mob)
    mob:addImmunity(xi.immunity.ELEGY)
    mob:addImmunity(xi.immunity.SLOW)
    mob:addImmunity(xi.immunity.LIGHT_SLEEP)
    mob:addImmunity(xi.immunity.DARK_SLEEP)
    mob:addImmunity(xi.immunity.PETRIFY)
    mob:addImmunity(xi.immunity.TERROR)
end

xi.sandworm.canSwallow = function(mob)
    -- Used at 5 to 24% in the captures, one to four moves after it could. JP Wiki: 25%, BG Wiki and FFXIclopedia: 40%
    return doomvoid[mob:getZoneID()] ~= nil and
        mob:getHPP() <= 25 and
        not mob:getData().swallowed
end

-- Called for each player Doomvoid hits. The first one asks for the run, the others are in the list by the time it is ready.
xi.sandworm.swallow = function(mob, player)
    local mobData = mob:getData()
    if mobData.swallowed then
        table.insert(mobData.swallowed, player:getID())
        return
    end

    local zoneId    = mob:getZoneID()
    local swallowed = { player:getID() }
    mobData.swallowed = swallowed

    xi.instance.createFor(player, doomvoid[zoneId].arena, 'doomvoid', function(instance)
        for _, memberId in ipairs(swallowed) do
            local member = GetPlayerByID(memberId)
            if instance and member and member:getZoneID() == zoneId then
                member:setInstance(instance)
                member:startCutscene(doomvoid[zoneId].event)
            end
        end
    end)

    -- Retail takes five seconds. The event is over in two, and an empty zone does not run timers.
    mob:timer(1000, function(mobArg)
        DespawnMob(mobArg:getID())
    end)
end

xi.sandworm.onEventFinish = function(player, csid)
    local front = doomvoid[player:getZoneID()]
    if csid == front.event and player:getInstance() then
        player:setPos(0, 0, 0, 0, front.arena)
    end
end
