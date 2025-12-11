local Players = game:GetService("Players")

local Lyra = require("@Packages/Lyra")
local Delta = require("@Packages/DeltaCompress")
local Signal = require("@Packages/Signal")
local Promise = require("@Packages/Promise")

local Types = require("@Shared/Types")
local Config = require("@Shared/Config")
local Remotes = require("@Shared/Remotes")
local PlayerDataConfig = require("@Shared/Config/PlayerData")

type PlayerData = Types.PlayerData

local IsClosed = false
local CachedData: {[Player]: PlayerData?} = {}
local ChangedSignal: Signal.Signal<Player, PlayerData, PlayerData?> = Signal.new()

local function DataChanged(Key: string, Data: PlayerData)
    local Player = Players:GetPlayerByUserId(tonumber(Key) :: number)

    if not Player then
        return
    end

    local PreviousData = CachedData[Player]

    local Buffer = Delta.diffImmutable(PreviousData, Data)
    Remotes.SyncData:FireClient(Player, Buffer)

    ChangedSignal:Fire(Player, Data, PreviousData)
    CachedData[Player] = Data
end

local Store = Lyra.createPlayerStore({
    name = `PlayerStoreV{Config.__VERSION__}`,
    template = PlayerDataConfig.Default,
    schema = function(data)
        local ok, reason = PlayerDataConfig.Schema:matches(data)
        return ok, tostring(reason)
    end,
    changedCallbacks = { DataChanged },
})

local function Initialize()
    Remotes.GetData.OnServerInvoke = function(_, UserId: number)
        local Player = Players:GetPlayerByUserId(UserId)

        if not Player then
            return
        end

        return CachedData[Player]
    end

    game:BindToClose(function()
        IsClosed = true
        Store:closeAsync()
    end)
end

local function GetData(Player: Player): PlayerData?
    return CachedData[Player]
end

local function OnDataChanged(Player: Player, Callback: (Data: PlayerData, PreviousData: PlayerData?) -> ())
    local Connection = ChangedSignal:Connect(function(ChangedPlayer: Player, Data: PlayerData, PreviousData: PlayerData?)
        if ChangedPlayer == Player then
            Callback(Data, PreviousData)
        end
    end)

    local LeavingPromise = Promise.fromEvent(Players.PlayerRemoving, function(leavingPlayer: Player)
        return leavingPlayer == Player
    end):andThen(function()
        Connection:Disconnect()
    end)

    Callback(CachedData[Player], nil)

    return function()
        LeavingPromise:cancel()
        Connection:Disconnect()
    end
end

local function PlayerAdded(Player: Player)
    Store:loadAsync(Player)
end

local function PlayerRemoving(Player: Player)
    Store:unloadAsync(Player)
end

local function IncrementCash(Player: Player, Amount: number)
    Store:updateAsync(Player, function(Data: PlayerData)
        Data.Currency.Cash += Amount
        return true
    end)
end

local function IncrementPlaytime(Player: Player)
    Store:updateAsync(Player, function(Data: PlayerData)
        Data.Playtime += 1
        return true
    end)
end

local Actions = {
    IncrementCash = IncrementCash,
    IncrementPlaytime = IncrementPlaytime,
}

for Key, Fn in Actions do
    Actions[Key] = function(...)
        if IsClosed then
            return
        end
        Fn(...)
    end
end

return {
    Initialize = Initialize,
    PlayerAdded = PlayerAdded,
    PlayerRemoving = PlayerRemoving,

    GetData = GetData,
    OnDataChanged = OnDataChanged,
    Actions = Actions,
}
