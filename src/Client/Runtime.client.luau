local App = require("@Client/Modules/Core/App")
local LocalPlayerStore = require("@Client/Modules/Core/LocalPlayerStore")

local function OnStart()
	LocalPlayerStore.Initialize()
	App.Initialize()

	LocalPlayerStore.OnDataChanged(function(Data: PlayerData, PreviousData: PlayerData?) 
		print(Data, PreviousData)
	end)
end

local function Run()
	OnStart()
end

Run()
