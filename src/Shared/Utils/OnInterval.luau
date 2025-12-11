
local RunService = game:GetService("RunService")

local function OnInterval(Delay: number, Callback: () -> ())
    local Last = tick()

    return RunService.Heartbeat:Connect(function()
        local Current = tick()
        if Current - Last >= Delay then
            Callback()
            Last = Current
        end
    end)
end

return OnInterval