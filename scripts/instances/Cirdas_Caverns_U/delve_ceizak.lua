-----------------------------------
-- Delve: Ceizak Battlegrounds
-- !addkeyitem celadon_yantric_planchette
-----------------------------------
local content = InstanceDelve:new()

content.steps =
{
    {
        name       = 'first',
        groups     = { 'twitherym', 'chapuli', 'scorpion' },
        timeLimit  = utils.minutes(15),
        keyItem    = xi.keyItem.IMPURE_CELADON_YGGZI,
        plasm      = 500,
        trashPlasm = 50,
    },
    {
        name       = 'second',
        groups     = { 'mastop', 'taxet' },
        opens      = '_pi6',
        keep       = true,
        keyItem    = xi.keyItem.SEMI_PURE_CELADON_YGGZI,
        plasm      = 750,
        trashPlasm = 50,
    },
    {
        name       = 'muyingwa',
        groups     = { 'muyingwa' },
        opens      = '_pi5',
        keyItem    = xi.keyItem.DETACHED_STINGER,
        plasm      = 60000,
        trashPlasm = 50,
        isBoss     = true,
    },
}

return content
