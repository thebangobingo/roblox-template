local Px = require("@App/Utils/Px")
local Vide = require("@Packages/Vide")

local Create = Vide.create

local function App()
	Px.UsePx()

	return Create "ScreenGui" {
		Name = "App",
	}
end

return App
