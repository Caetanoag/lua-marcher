local Grid = require("src.grid")
local MarchingSquares = require("src.marching")
local Sampler = require("src.sampler")
local circleEquation = function(x, y)
	local radius = 3
	return x ^ 2 + y ^ 2 - radius ^ 2
end

local DRAWING_SCALE = 5
local fieldSampler = Sampler:new()
local samples = fieldSampler:sample2D(circleEquation, { -3, 3 }, { -3, 3 })
local classifiedSamples = MarchingSquares:new(samples):classifySamples(0)

print(#classifiedSamples)
function love.draw()
	for y = 1, #classifiedSamples do
		for x = 1, #classifiedSamples[1] do
			local color = classifiedSamples[y][x] == 1 and { 0, 1, 0, 1 } or { 0, 0, 1, 1 }
			love.graphics.setColor(color)

			love.graphics.rectangle("fill", x * DRAWING_SCALE, y * DRAWING_SCALE, DRAWING_SCALE, DRAWING_SCALE)
		end
	end
end
