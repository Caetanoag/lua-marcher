local Grid = require("src.grid")
---Implementation of the Marching Squares
---algorithm as a reusable class
---@class MarchingSquares
---@field samples Sample[][]
local MarchingSquares = {}
MarchingSquares.__index = MarchingSquares

---Marching Squares class constructor
---@param samples Sample[][]
---@return MarchingSquares
function MarchingSquares:new(samples)
	return setmetatable({ samples = samples }, self)
end

---Classifies the grid and separate the values into two groups.
---`1` represents greater or equal than the target
---`0` represents lesser than the target
---@param target number
---@return number[][]
function MarchingSquares:classifySamples(target)
	local result = {}

	for y = 1, #self.samples do
		result[y] = {}
		for x = 1, #self.samples[1] do
			result[y][x] = self.samples[y][x].value >= target and 1 or 0
		end
	end
	return result
end

return MarchingSquares
