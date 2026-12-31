-----------------------------------
-- A mob reports the mobs.yaml template it spawned from
-----------------------------------

describe('Template name', function()
    ---@type CClientEntityPair
    local player

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.RUAUN_GARDENS })
    end)

    it('names the template, not the script the spawn runs', function()
        -- An alcove Groundskeeper: its template is Groundskeeper_5128, its script Groundskeeper.
        local mob = player.entities:get(17309938)
        assert(mob, 'alcove Groundskeeper not found')

        assert(mob:getName() == 'Groundskeeper', 'expected the script name')
        assert(mob:getTemplateName() == 'Groundskeeper_5128', 'expected the template name')
    end)
end)
