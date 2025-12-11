local Players = game:GetService("Players")

local PlayerStore = require("@Server/Modules/Core/PlayerStore")
local OnInterval = require("@Shared/Utils/OnInterval")

local function TrackPlaytime()
    OnInterval(1, function()  
        for _, Player in Players:GetPlayers() do
            PlayerStore.Actions.IncrementPlaytime(Player)
        end
    end)
end

return {
    TrackPlaytime = TrackPlaytime,
}