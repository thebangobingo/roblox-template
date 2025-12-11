local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

type Cleanup = () -> ()

export type Observer<T> = {
	Add: (Instance: T, Cleanup: Cleanup?) -> (),
	Remove: (Instance: T) -> (),
	Clear: () -> (),
}

local function Noop() end

local function CreateObserver<T>(Setup: (Observer<T>) -> Cleanup): Cleanup
	local Cleanups: { [T]: Cleanup } = {}

	local function Add(Instance: T, Cleanup: Cleanup?)
		if Cleanups[Instance] then
			Cleanups[Instance]()
		end
		Cleanups[Instance] = Cleanup or Noop
	end

	local function Remove(Instance: T)
		local Cleanup = Cleanups[Instance]
		if Cleanup then
			Cleanups[Instance] = nil
			Cleanup()
		end
	end

	local function Clear()
		for Instance, Cleanup in Cleanups do
			Cleanup()
			Cleanups[Instance] = nil
		end
	end

	local Stop = Setup({
		Add = Add,
		Remove = Remove,
		Clear = Clear,
	})

	return function()
		Stop()
		Clear()
	end
end

local function ObserveTag<T>(Tag: string, Callback: (T) -> Cleanup?): Cleanup
	return CreateObserver(function(Observer: Observer<T>)
		local InstanceAdded = CollectionService:GetInstanceAddedSignal(Tag):Connect(function(Instance: any)
			Observer.Add(Instance, Callback(Instance))
		end)

		local InstanceRemoved = CollectionService:GetInstanceRemovedSignal(Tag):Connect(function(Instance: any)
			Observer.Remove(Instance)
		end)

		for _, Instance: any in CollectionService:GetTagged(Tag) do
			Observer.Add(Instance, Callback(Instance))
		end

		return function()
			InstanceAdded:Disconnect()
			InstanceRemoved:Disconnect()
		end
	end)
end

local function ObservePlayers(Callback: (Player) -> Cleanup?): Cleanup
	return CreateObserver(function(Observer)
		local PlayerAdded = Players.PlayerAdded:Connect(function(Player)
			Observer.Add(Player, Callback(Player))
		end)

		local PlayerRemoving = Players.PlayerRemoving:Connect(function(Player)
			Observer.Remove(Player)
		end)

		for _, Player in Players:GetPlayers() do
			Observer.Add(Player, Callback(Player))
		end

		return function()
			PlayerAdded:Disconnect()
			PlayerRemoving:Disconnect()
		end
	end)
end

local function ObserveCharacter(Player: Player, Callback: (Model) -> Cleanup?): Cleanup
	return CreateObserver(function(Observer)
		local CharacterAdded = Player.CharacterAdded:Connect(function(Character)
			-- Only one character at a time
			Observer.Clear()
			Observer.Add(Character, Callback(Character))
		end)

		local CharacterRemoving = Player.CharacterRemoving:Connect(function(Character)
			Observer.Remove(Character)
		end)

		if Player.Character then
			Observer.Add(Player.Character, Callback(Player.Character))
		end

		return function()
			CharacterAdded:Disconnect()
			CharacterRemoving:Disconnect()
		end
	end)
end

local function ObserveChildWhichIsA<T>(Parent: Instance, ClassName: string, Callback: (T) -> Cleanup?): Cleanup
	return CreateObserver(function(Observer)
		local ChildAdded = Parent.ChildAdded:Connect(function(Child)
			if Child:IsA(ClassName) then
				Observer.Add(Child, Callback(Child))
			end
		end)

		local ChildRemoving = Parent.ChildRemoved:Connect(function(Child)
			if Child:IsA(ClassName) then
				Observer.Remove(Child)
			end
		end)

		for _, Child in Parent:GetChildren() do
			if Child:IsA(ClassName) then
				Observer.Add(Child, Callback(Child))
			end
		end

		return function()
			ChildAdded:Disconnect()
			ChildRemoving:Disconnect()
		end
	end)
end

return {
	CreateObserver = CreateObserver,
	ObserveTag = ObserveTag,
	ObserveCharacter = ObserveCharacter,
	ObservePlayers = ObservePlayers,
	ObserveChildWhichIsA = ObserveChildWhichIsA,
}