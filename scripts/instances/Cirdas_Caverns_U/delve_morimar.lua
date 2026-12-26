-----------------------------------
-- Delve: Morimar Basalt Fields
-- !addkeyitem alizarin_yantric_planchette
-----------------------------------
local content = InstanceDelve:new()

content.steps =
{
    {
        name       = 'first',
        groups     = { 'matamata', 'raptor', 'tarichuk' },
        timeLimit  = utils.minutes(15),
        keyItem    = xi.keyItem.IMPURE_ALIZARIN_YGGZI,
        plasm      = 500,
        trashPlasm = 50,
    },
    {
        name       = 'second',
        groups     = { 'tutewehiwehi', 'kurma' },
        opens      = '_pia',
        keep       = true,
        keyItem    = xi.keyItem.SEMI_PURE_ALIZARIN_YGGZI,
        plasm      = 750,
        trashPlasm = 50,
    },
    {
        name       = 'tojil',
        groups     = { 'tojil' },
        opens      = '_pib',
        keyItem    = xi.keyItem.FLAME_SCARRED_SKULL,
        plasm      = 60000,
        trashPlasm = 50,
        isBoss     = true,
    },
}

return content
