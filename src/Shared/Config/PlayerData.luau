
local Types = require("@Shared/Types")
local Gt = require("@Packages/Gt")

type PlayerData = Types.PlayerData

local Default: PlayerData = {
    Playtime = 0,
    Currency = {
        Cash = 0,
    },
    Metadata = {
        JoinDate = os.time(),
        Receipts = {},
    }
}

local Schema: PlayerData = Gt.table({
    Playtime = Gt.number(),
    Currency = Gt.table({
        Cash = Gt.number(),
    }),
    Metadata = Gt.table({
        JoinDate = Gt.number(),
        Receipts = Gt.dictionary(Gt.string(), Gt.boolean()),
    }),
})

return {
    Default = Default,
    Schema = Gt.build(Schema),
}