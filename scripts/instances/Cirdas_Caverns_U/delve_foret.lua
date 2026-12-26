-----------------------------------
-- Delve: Foret de Hennetiel
-- !addkeyitem zaffre_yantric_planchette
-----------------------------------
local content = InstanceDelve:new()

content.steps =
{
    {
        name       = 'first',
        groups     = { 'craklaw', 'uragnite', 'jagil' },
        timeLimit  = utils.minutes(15),
        keyItem    = xi.keyItem.IMPURE_ZAFFRE_YGGZI,
        plasm      = 500,
        trashPlasm = 50,
    },
    {
        name       = 'second',
        groups     = { 'nerrivik', 'krabakarpo' },
        opens      = '_pie',
        keep       = true,
        keyItem    = xi.keyItem.SEMI_PURE_ZAFFRE_YGGZI,
        plasm      = 750,
        trashPlasm = 50,
    },
    {
        name       = 'dakuwaqa',
        groups     = { 'dakuwaqa' },
        opens      = '_pi5',
        keyItem    = xi.keyItem.CRAGGY_FIN,
        plasm      = 60000,
        trashPlasm = 50,
        isBoss     = true,
    },
}

return content
