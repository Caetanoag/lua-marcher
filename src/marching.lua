local Grid = require("src.grid")
---Implementation of the Marching Squares
---algorithm as a reusable class
---@class MarchingSquares
---@field equation function
local MarchingSquares = {}
MarchingSquares.__index = MarchingSquares

---Marching Squares class constructor
---@param equation function
---@return MarchingSquares
function MarchingSquares:new(equation)
	return setmetatable({ equation = equation }, self)
end

---Classifies the grid and separate the values into two groups.
---@param grid Grid
---@param target number
function MarchingSquares:classifySamples(grid, target)
	local gResult = Grid:new(grid.width, grid.height)

	for y = 1, grid.height do
		for x = 1, grid.width do
			local point = grid.points[y][x]
			local value = self.equation(point.x, point.y)

			gResult.grid[y][x] = value >= target and 1 or 0
		end
	end

	return gResult
end

return MarchingSquares
