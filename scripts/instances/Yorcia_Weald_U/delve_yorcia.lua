-----------------------------------
-- Delve: Yorcia Weald
-- !addkeyitem russet_yantric_planchette
-----------------------------------
local content = InstanceDelve:new()

content.steps =
{
    {
        name       = 'first',
        groups     = { 'xagnar', 'laevvid', 'morseiu' },
        timeLimit  = utils.minutes(15),
        keyItem    = xi.keyItem.IMPURE_RUSSET_YGGZI,
        plasm      = 1500,
        trashPlasm = 100,
    },
    {
        name       = 'second',
        groups     = { 'ircinraq', 'hyoscya' },
        opens      = '_7bj',
        keep       = true,
        keyItem    = xi.keyItem.SEMI_PURE_RUSSET_YGGZI,
        plasm      = 3000,
        trashPlasm = 150,
    },
    {
        name       = 'wopket',
        groups     = { 'wopket' },
        opens      = '_pe9',
        keyItem    = xi.keyItem.PIECE_OF_INVIOLABLE_BARK,
        plasm      = 180000,
        trashPlasm = 200,
        isBoss     = true,
    },
}

return content
