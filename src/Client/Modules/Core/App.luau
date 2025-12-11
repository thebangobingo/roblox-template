local Players = game:GetService("Players")

local App = require("@App/App")
local Vide = require("@Packages/Vide")

local Mount = Vide.mount

local function Initialize()
	Mount(App, Players.LocalPlayer.PlayerGui)
end

return {
	Initialize = Initialize,
}
