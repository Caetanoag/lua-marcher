local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
---Representation of a 2D grid of squares
---@class Grid
---@field width number
---@field height number
---@field points Vector2[][]
---@field squares Rectangle[][]
---@field grid number[][]
local Grid = {}
Grid.__index = Grid

---Constructor for Grid
---@param width number
---@param height number
---@return Grid
function Grid:new(width, height)
	local points = {}
	local squares = {}
	local g = {}
	for y = 1, height do
		g[y] = {}
		points[y] = {}
		squares[y] = {}
		for x = 1, width do
			points[y][x] = Vector2:new(x, y)
			squares[y][x] = Rectangle:new(Vector2:new(x, y), 1, 1)
			g[y][x] = -1
		end
	end
	return setmetatable({
		width = width,
		height = height,
		points = points,
		squares = squares,
		grid = g,
	}, self)
end

function Grid:newCartesian(width, height)
	local points = {}
	local squares = {}
	local g = {}

	for y = 1, height do
		g[y] = {}
		points[y] = {}
		squares[y] = {}
		for x = 1, width do
			local gX = x - (width + 1) / 2
			local gY = (height + 1) / 2 - y

			points[y][x] = Vector2:new(gX, gY)
			squares[y][x] = Rectangle:new(Vector2:new(gX, gY), 1, 1)

			g[y][x] = -1
		end
	end

	return setmetatable({
		width = width,
		height = height,
		points = points,
		squares = squares,
		grid = g,
	}, self)
end
return Grid
