local Players = game:GetService("Players")

local PlayerStore = require("@Server/Modules/Core/PlayerStore")
local PlayerStats = require("@Server/Modules/Core/PlayerStats")
local Leaderstats = require("@Server/Modules/Core/Leaderstats")

local Observers = require("@Shared/Utils/Observers")
local OnInterval = require("@Shared/Utils/OnInterval")

local function OnPlayerAdded(Player: Player)
	PlayerStore.PlayerAdded(Player)
	Leaderstats.PlayerAdded(Player)
end

local function OnPlayerRemoving(Player: Player)
	PlayerStore.PlayerRemoving(Player)
end

local function OnStart()
	PlayerStore.Initialize()
	PlayerStats.TrackPlaytime()

	Observers.ObservePlayers(function(Player: Player)
		local Connection = OnInterval(0.1, function()
			PlayerStore.Actions.IncrementCash(Player, 1)
		end)

		return function()
			Connection:Disconnect()
		end
	end)
end

local function Run()
	OnStart()

	for _, Player in Players:GetPlayers() do
		task.spawn(function()
			OnPlayerAdded(Player)
		end)
	end

	Players.PlayerAdded:Connect(OnPlayerAdded)
	Players.PlayerRemoving:Connect(OnPlayerRemoving)
end

Run()