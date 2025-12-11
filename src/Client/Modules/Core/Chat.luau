local TextChatService = game:GetService("TextChatService")

local function GetChannel(Name: string): TextChannel?
	local TextChannels = TextChatService:FindFirstChild("TextChannels")
	return TextChannels and TextChannels:FindFirstChild(Name) :: TextChannel?
end

local function _DisplaySystemMessage(Message: string)
	local Channel = GetChannel("RBXSystem")
	if Channel then
		Channel:DisplaySystemMessage(Message)
	end
end
