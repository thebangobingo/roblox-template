local Players = game:GetService("Players")

local Signal = require("@Packages/Signal")
local Delta = require("@Packages/DeltaCompress")

local Remotes = require("@Shared/Remotes")
local Types = require("@Shared/Types")

type PlayerData = Types.PlayerData

local ChangedSignal: Signal.Signal<PlayerData, PlayerData?> = Signal.new()
local CurrentData: PlayerData?

local function Initialize()

    CurrentData = Remotes.GetData:InvokeServer(Players.LocalPlayer.UserId)

    Remotes.SyncData.OnClientEvent:Connect(function(Diff: buffer?)
        local NewData: PlayerData = Delta.applyImmutable(CurrentData, Diff)
        ChangedSignal:Fire(NewData, CurrentData)
        CurrentData = NewData
    end)

end

local function GetData(UserId: number?): PlayerData?
    if not UserId then
        return CurrentData
    end

    return Remotes.GetData:InvokeServer(UserId)
end

local function OnDataChanged(Callback: (Data: PlayerData, PreviousData: PlayerData?) -> ())

    if CurrentData then
        Callback(CurrentData, nil)
    end

    local Connection = ChangedSignal:Connect(Callback)

    return function()
        Connection:Disconnect()
    end
end

return {
    Initialize = Initialize,
    GetData = GetData,
    OnDataChanged = OnDataChanged,
}


