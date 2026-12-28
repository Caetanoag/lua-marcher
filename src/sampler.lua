local Sample = require("src.sample")

---@alias Interval [number, number]

---Class used for scalar field sampling.
---@class Sampler
---@field step number
local Sampler = {}
Sampler.__index = Sampler

---Creates a scalar field sampler.
---@param step number? Sampling interval
---@return Sampler
function Sampler:new(step)
	step = step or 0.1
	assert(step > 0, "Sampling step must be positive")

	return setmetatable({
		step = step,
	}, self)
end
---@param interval Interval
---@return integer
function Sampler:getSubdivisionCount(interval)
	return math.floor((interval[2] - interval[1]) / self.step + 1e-9)
end
---@param equation fun(x: number): number
---@param intervalX Interval
---@return Sample[]
function Sampler:sample1D(equation, intervalX)
	local result = {}
	assert(intervalX[1] <= intervalX[2], "[ERROR] Invalid X interval")
	local nx = self:getSubdivisionCount(intervalX)

	for ix = 0, nx do
		local x = intervalX[1] + ix * self.step
		result[ix + 1] = Sample:new(x, nil, equation(x))
	end

	return result
end
---@param equation fun(x: number, y: number): number
---@param intervalX Interval
---@param intervalY Interval
---@return Sample[][]
function Sampler:sample2D(equation, intervalX, intervalY)
	local result = {}
	assert(intervalX[1] <= intervalX[2], "[ERROR] Invalid X interval")
	assert(intervalY[1] <= intervalY[2], "[ERROR] Invalid Y interval")
	local nx = self:getSubdivisionCount(intervalX)

	local ny = self:getSubdivisionCount(intervalY)

	for iy = 0, ny do
		local y = intervalY[1] + iy * self.step
		local row = {}

		for ix = 0, nx do
			local x = intervalX[1] + ix * self.step
			row[ix + 1] = Sample:new(x, y, equation(x, y))
		end

		result[iy + 1] = row
	end

	return result
end

return Sampler
