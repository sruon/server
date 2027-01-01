describe('Multiple target damage reduction', function()
    local keepAlive = xi.test.helpers.useUnkillableMob()

    it('applies to a mob nuke that hits two players', function()
        local pConfig =
        {
            zone  = xi.zone.WEST_RONFAURE,
            job   = xi.job.WAR,
            level = 75,
        }

        local p1 = xi.test.world:spawnPlayer(pConfig)
        local p2 = xi.test.world:spawnPlayer(pConfig)
        p1:setUnkillable(true)
        p2:setUnkillable(true)
        p1.actions:inviteToParty(p2)
        p2.actions:acceptPartyInvite()

        local mob = p1.entities:get('Wild_Rabbit')
        mob:respawn()
        keepAlive(mob)
        mob:clearPath()
        mob:setAutoAttackEnabled(false)
        mob:setMobMod(xi.mobMod.NO_SPELL_COST, 1)
        p1.entities:moveTo(mob:getID())
        p2.entities:moveTo(mob:getID())

        local mtdr = spy('xi.spells.damage.calculateMTDR')
        mob:castSpell(xi.magic.spell.BLIZZAGA, p1)
        for _ = 1, 10 do
            xi.test.world:skipTime(1)
            xi.test.world:tickEntity(mob)
        end

        mtdr:called(2)
        for _, call in ipairs(mtdr.calls) do
            assert(call.returned == 0.8, string.format('expected 0.8 on two targets, got %s', tostring(call.returned)))
        end
    end)
end)
