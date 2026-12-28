local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
---Representation of a 2D grid of squares
---@class Grid
---@field width number
---@field height number
---@field points Vector2[]
---@field squares Rectangle[]
local Grid = {}
Grid.__index = Grid

---Constructor for Grid
---@param width number
---@param height number
---@return Grid
function Grid:new(width, height)
	local points = {}
	local squares = {}
	for y = 1, height do
		for x = 1, width do
			points[#points + 1] = Vector2:new(x, y)
			squares[y][x] = Rectangle:new(Vector2:new(x, y), 1, 1)
		end
	end
	return setmetatable({
		width = width,
		height = height,
		points = points,
		squares = squares,
	}, self)
end

return Grid
