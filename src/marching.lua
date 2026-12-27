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
