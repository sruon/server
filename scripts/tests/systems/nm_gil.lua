describe('Notorious monster gil', function()
    local cases =
    {
        { zone = xi.zone.MOUNT_ZHAYOLM,    name = 'Sarameya', gil = 9000 },
        { zone = xi.zone.WAJAOM_WOODLANDS, name = 'Tinnin',   gil = 9000 },
    }

    for _, case in ipairs(cases) do
        it(string.format('%s gives a solo player %d gil', case.name, case.gil), function()
            local player = xi.test.world:spawnPlayer({ zone = case.zone, job = xi.job.WAR, level = 99 })
            local mob    = player.entities:moveTo(case.name)
            mob:spawn()
            -- Tinnin stays unkillable until its heads are gone.
            mob:setUnkillable(false)

            local gilBefore = player:getGil()
            player:claimAndKillMob(mob)

            assert(player:getGil() == gilBefore + case.gil, string.format('expected %d gil, got %d', case.gil, player:getGil() - gilBefore))
        end)
    end
end)
