local function Damp(Lambda: number, Dt: number): number
	return 1 - math.exp(-Lambda * Dt)
end

local function SignedPercentage(Value: number): string
	local Sign = if Value >= 0 then "+" else "-"
	return `{Sign}{math.round(math.abs(Value) * 100)}%`
end

return {
	Damp = Damp,
	SignedPercentage = SignedPercentage,
}
