-- Pins the resist modifiers a summoned pet gets from its species and pet data.
-- Every damage taken modifier is 0 for these pets.

local function assertResists(pet, expected)
    for mod, value in pairs(expected) do
        local actual = pet:getMod(mod)
        assert(actual == value, string.format('mod %d: expected %d, got %d', mod, value, actual))
    end
end

local function allResists(ranks)
    local resists =
    {
        [xi.mod.SLASH_SDT]   = 0,
        [xi.mod.PIERCE_SDT]  = 0,
        [xi.mod.HTH_SDT]     = 0,
        [xi.mod.IMPACT_SDT]  = 0,
        [xi.mod.UDMGMAGIC]   = 0,
        [xi.mod.FIRE_SDT]    = 0,
        [xi.mod.ICE_SDT]     = 0,
        [xi.mod.WIND_SDT]    = 0,
        [xi.mod.EARTH_SDT]   = 0,
        [xi.mod.THUNDER_SDT] = 0,
        [xi.mod.WATER_SDT]   = 0,
        [xi.mod.LIGHT_SDT]   = 0,
        [xi.mod.DARK_SDT]    = 0,
    }

    for mod, value in pairs(ranks) do
        resists[mod] = value
    end

    return resists
end

describe('Pet resists', function()
    local player

    before_each(function()
        player = xi.test.world:spawnPlayer({ job = xi.job.SMN, level = 75 })
    end)

    it('gives an avatar its species resist ranks', function()
        player:spawnPet(xi.petId.IFRIT)

        assertResists(player:getPet(), allResists(
        {
            [xi.mod.FIRE_RES_RANK]        = 11,
            [xi.mod.ICE_RES_RANK]         = 11,
            [xi.mod.WIND_RES_RANK]        = 11,
            [xi.mod.EARTH_RES_RANK]       = 11,
            [xi.mod.THUNDER_RES_RANK]     = 11,
            [xi.mod.WATER_RES_RANK]       = -3,
            [xi.mod.LIGHT_RES_RANK]       = 11,
            [xi.mod.DARK_RES_RANK]        = 11,
            [xi.mod.PARALYZE_RES_RANK]    = 11,
            [xi.mod.BIND_RES_RANK]        = 11,
            [xi.mod.SILENCE_RES_RANK]     = 11,
            [xi.mod.SLOW_RES_RANK]        = 11,
            [xi.mod.POISON_RES_RANK]      = -3,
            [xi.mod.LIGHT_SLEEP_RES_RANK] = 11,
            [xi.mod.DARK_SLEEP_RES_RANK]  = 11,
            [xi.mod.BLIND_RES_RANK]       = 11,
            [xi.mod.STUN_RES_RANK]        = 11,
            [xi.mod.GRAVITY_RES_RANK]     = 11,
        }))
    end)

    it('gives a jug pet its species resist ranks', function()
        player:changeJob(xi.job.BST)
        player:spawnPet(xi.petId.SHEEP_FAMILIAR)

        assertResists(player:getPet(), allResists(
        {
            [xi.mod.FIRE_RES_RANK]        = -2,
            [xi.mod.ICE_RES_RANK]         = 0,
            [xi.mod.WIND_RES_RANK]        = -2,
            [xi.mod.EARTH_RES_RANK]       = -2,
            [xi.mod.THUNDER_RES_RANK]     = -3,
            [xi.mod.WATER_RES_RANK]       = -3,
            [xi.mod.LIGHT_RES_RANK]       = -2,
            [xi.mod.DARK_RES_RANK]        = -2,
            [xi.mod.PARALYZE_RES_RANK]    = 0,
            [xi.mod.BIND_RES_RANK]        = 0,
            [xi.mod.SILENCE_RES_RANK]     = -2,
            [xi.mod.SLOW_RES_RANK]        = -2,
            [xi.mod.POISON_RES_RANK]      = -3,
            [xi.mod.LIGHT_SLEEP_RES_RANK] = -2,
            [xi.mod.DARK_SLEEP_RES_RANK]  = -2,
            [xi.mod.BLIND_RES_RANK]       = -2,
            [xi.mod.STUN_RES_RANK]        = -3,
            [xi.mod.GRAVITY_RES_RANK]     = -2,
        }))
    end)
end)
