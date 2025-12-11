
local PlayerStore = require("./PlayerStore")

local function PlayerAdded(Player: Player)

    local Leaderstats = Instance.new("Folder")
    Leaderstats.Name = "leaderstats"
    Leaderstats.Parent = Player

    local Cash = Instance.new("IntValue")
    Cash.Name = "💵 Cash"
    Cash.Parent = Leaderstats

    PlayerStore.OnDataChanged(Player, function(Data)
        Cash.Value = Data.Currency.Cash
    end)
end

return {
    PlayerAdded = PlayerAdded,
}