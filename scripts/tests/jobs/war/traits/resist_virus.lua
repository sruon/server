describe('Resist Virus', function()
    it('is learned by Warrior at level 15', function()
        local below = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 14 })
        local at    = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 15 })

        assert(not below:hasTrait(xi.trait.RESIST_VIRUS), 'Warrior 14 should not have Resist Virus')
        assert(at:hasTrait(xi.trait.RESIST_VIRUS), 'Warrior 15 should have Resist Virus')
    end)
end)
