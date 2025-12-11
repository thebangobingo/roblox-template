local Gt = require("@Packages/Gt")
local Lib = require(script.Lib)

local Remotes = {
	Assert = Lib.Assert,
	GetData = Lib.Callback(Gt.number()).Returns(Gt.optional(Gt.any())),
	SyncData = Lib.Event(Gt.optional(Gt.buffer())),
}

return Remotes
