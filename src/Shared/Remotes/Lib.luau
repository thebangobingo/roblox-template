--[[
	Thin RemoteEvent and RemoteFunction wrapper for type safety.
	Use `Assert` to ensure the arguments match the expected types.
]]

local RunService = game:GetService("RunService")

local Gt = require("@Packages/Gt")

export type Event<Args...> = {
	FireServer: (Self: Event<Args...>, Args...) -> (),
	FireClient: (Self: Event<Args...>, Player: Player, Args...) -> (),
	FireAllClients: (Self: Event<Args...>, Args...) -> (),
	OnServerEvent: RBXScriptSignal<(Player, Args...)>,
	OnClientEvent: RBXScriptSignal<Args...>,
}

export type Callback<Args..., Results...> = {
	InvokeServer: (Self: Callback<Args..., Results...>, Args...) -> Results...,
	OnServerInvoke: (Player: Player, Args...) -> Results...,
}

type EventConstructor = <Args...>(Args...) -> Event<Args...>

type CallbackConstructor = <Args...>(Args...) -> {
	Returns: <Results...>() -> Callback<Args..., Results...>,
}

local IS_CLIENT = RunService:IsClient()
local IS_SERVER = RunService:IsServer()
local IS_TEST = RunService:IsStudio() and not RunService:IsRunning()

local Counter = 0
local Schemas: { [any]: Gt.Type } = {}

local Event: EventConstructor
local Callback: CallbackConstructor

local function NextId(): string
	Counter += 1
	return `{Counter}`
end

if IS_TEST then
	function Event()
		return Instance.new("RemoteEvent")
	end

	function Callback()
		return {
			Returns = function()
				return Instance.new("RemoteFunction")
			end,
		}
	end
elseif IS_CLIENT then
	function Event(...: any)
		local Instance = script:WaitForChild(NextId())
		assert(Instance:IsA("RemoteEvent"), `Expected RemoteEvent, got {Instance.ClassName}`)
		Schemas[Instance] = Gt.build(...)
		return Instance
	end

	function Callback(...: any)
		local Instance = script:WaitForChild(NextId())
		assert(Instance:IsA("RemoteFunction"), `Expected RemoteFunction, got {Instance.ClassName}`)
		Schemas[Instance] = Gt.build(...)
		return {
			Returns = function()
				return Instance
			end,
		}
	end
elseif IS_SERVER then
	function Event(...: any)
		local Instance = Instance.new("RemoteEvent")
		Instance.Name = NextId()
		Instance.Parent = script
		Schemas[Instance] = Gt.build(...)
		return Instance
	end

	function Callback(...: any)
		local Instance = Instance.new("RemoteFunction")
		Instance.Name = NextId()
		Instance.Parent = script
		Schemas[Instance] = Gt.build(...)
		return {
			Returns = function()
				return Instance
			end,
		}
	end
end

local function Assert<T...>(Remote: Event<T...> | Callback<T..., ...any>, ...: T...): T...
	return Schemas[Remote]:assert(...)
end

return {
	Assert = Assert,
	Event = Event :: EventConstructor,
	Callback = Callback :: CallbackConstructor,
}