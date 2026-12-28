local Grid = require("src.grid")
local MarchingSquares = require("src.marching")

local circleEquation = function(x, y)
	local radius = 10
	return x ^ 2 + y ^ 2 - radius ^ 2
end

local g = Grid:newCartesian(50, 50)
local marcher = MarchingSquares:new(circleEquation)
local contour = marcher:classifySamples(g, 0)
for y = 1, contour.height do
	for x = 1, contour.width do
		io.write(string.format("%2d ", contour.grid[y][x]))
	end
	io.write("\n")
end
print(contour)

function love.draw()
	for y = 1, contour.height do
		for x = 1, contour.width do
			local color = contour.grid[y][x] == 1 and { 0, 1, 0, 1 } or { 0, 0, 1, 1 }
			love.graphics.setColor(color)

			love.graphics.rectangle("fill", x * 10, y * 10, 10, 10)
		end
	end
end
