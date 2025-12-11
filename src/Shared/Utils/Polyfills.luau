local Random = Random

if not Random then
	local RandomPolyfill = {}
	RandomPolyfill.__index = RandomPolyfill

	function RandomPolyfill.new(Seed: number?): any
		if Seed then
			math.randomseed(Seed)
		end
		return setmetatable({}, RandomPolyfill)
	end

	function RandomPolyfill:NextNumber(Min: number?, Max: number?): number
		return math.lerp(Min or 0, Max or 1, math.random())
	end

	function RandomPolyfill:NextInteger(Min: number, Max: number): number
		return math.random(Min, Max)
	end

	Random = RandomPolyfill :: never
end

return {
	Random = Random,
}