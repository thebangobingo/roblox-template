local Vide = require("@Packages/Vide")

local Cleanup = Vide.cleanup
local Derive = Vide.derive
local Effect = Vide.effect
local Source = Vide.source

local BASE_RESOLUTION = Vector2.new(1280, 720)
local DOMINANT_AXIS = 0.5
local SCALE_POINTS = { 0.5, 0.75, 1, 1.25, 1.5, 1.75, 2, 3 }

local CurrentScale = Source(1)

--[[
	Apply additional modifications to the scale factor here if desired.
]]
local function ModifyScale(Scale: number): number
	-- Downscale slower than upscale
	Scale ^= 0.5

	-- Snap to predefined scale points
	for _, Point in SCALE_POINTS do
		if Scale < Point then
			return Point
		end
	end

	return SCALE_POINTS[#SCALE_POINTS]
end

local function UsePx()
	local ViewportSize = Source(Vector2.new(0, 0))

	local GetConstrainedViewportSize = Derive(function()
		local Viewport = ViewportSize()
		local ConstrainedAspectRatio = math.min(Viewport.X / Viewport.Y, 16 / 9)

		return Vector2.new(Viewport.Y * ConstrainedAspectRatio, Viewport.Y)
	end)

	Effect(function()
		local Viewport = GetConstrainedViewportSize()
		local ScaleX = math.log(Viewport.X / BASE_RESOLUTION.X, 2)
		local ScaleY = math.log(Viewport.Y / BASE_RESOLUTION.Y, 2)

		CurrentScale(ModifyScale(2 ^ math.lerp(ScaleX, ScaleY, DOMINANT_AXIS)))
	end)

	Cleanup(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		ViewportSize(workspace.CurrentCamera.ViewportSize)
	end))

	ViewportSize(workspace.CurrentCamera.ViewportSize)
end

local function SetScale(Scale: number)
	CurrentScale(Scale)
end

local function Px(X: number): () -> number
	return function()
		return math.round(X * CurrentScale())
	end
end

local function Raw(Scaled: number): number
	return math.round(Scaled / CurrentScale())
end

local function Scale(X: number): () -> number
	return function()
		return X * CurrentScale()
	end
end

local function Offset(X: number, Y: number): () -> UDim2
	return function()
		return UDim2.fromOffset(Px(X)(), Px(Y)())
	end
end

local function Udim2(XScale: number, XOffset: number, YScale: number, YOffset: number): () -> UDim2
	return function()
		return UDim2.new(XScale, Px(XOffset)(), YScale, Px(YOffset)())
	end
end

local function Udim(Scale: number, Offset: number): () -> UDim
	return function()
		return UDim.new(Scale, Px(Offset)())
	end
end

return setmetatable({
	UsePx = UsePx,
	SetScale = SetScale,
	Raw = Raw,
	Scale = Scale,
	Offset = Offset,
	Udim2 = Udim2,
	Udim = Udim,
}, {
	__call = function(_, Value: number): () -> number
		return Px(Value)
	end,
})