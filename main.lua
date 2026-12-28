local Vector2 = require("src.geometry.vector2")
local MarchingSquares = require("src.marching")
local Sampler = require("src.sampler")
local Circle = require("src.geometry.circle")
local CARTESIAN_INTERVAL = { -15, 15 }

local balls = {
	{ circle = Circle:new(2.5, Vector2:new(-1.8, 0)), speed = 6, velocity = Vector2:new(-1, 1):normalize() },
	{ circle = Circle:new(3.1, Vector2:new(1.8, 0)), speed = 4, velocity = Vector2:new(1, -1):normalize() },
	{ circle = Circle:new(6.4, Vector2:new(3.8, 0)), speed = 6, velocity = Vector2:new(-1, -1):normalize() },
	{ circle = Circle:new(4.2, Vector2:new(5.0, 0)), speed = 4, velocity = Vector2:new(1, 1):normalize() },
}

local function metaBallEquation(x, y)
	local value = 0

	for _, ball in ipairs(balls) do
		local dx = x - ball.circle.center.x
		local dy = y - ball.circle.center.y
		local distanceSquared = dx ^ 2 + dy ^ 2

		value = value + ball.circle.radius ^ 2 / (distanceSquared + 1e-6)
	end

	return value
end
local fieldSampler = Sampler:new()
local samples = fieldSampler:sample2D(metaBallEquation, CARTESIAN_INTERVAL, CARTESIAN_INTERVAL)
local segments = MarchingSquares:new(samples):extractContour(1)

function love.update(dt)
	for _, ball in ipairs(balls) do
		ball.circle.center = ball.circle.center + ball.velocity * ball.speed * dt
		if
			(ball.circle.center.x + ball.circle.radius >= CARTESIAN_INTERVAL[2])
			or (ball.circle.center.x - ball.circle.radius <= CARTESIAN_INTERVAL[1])
		then
			ball.velocity.x = -ball.velocity.x
		end
		if
			(ball.circle.center.y + ball.circle.radius >= CARTESIAN_INTERVAL[2])
			or (ball.circle.center.y - ball.circle.radius <= CARTESIAN_INTERVAL[1])
		then
			ball.velocity.y = -ball.velocity.y
		end
	end
	samples = fieldSampler:sample2D(metaBallEquation, CARTESIAN_INTERVAL, CARTESIAN_INTERVAL)

	segments = MarchingSquares:new(samples):extractContour(1)
end
function love.draw()
	local width, height = love.graphics.getDimensions()
	local domainSize = CARTESIAN_INTERVAL[2] - CARTESIAN_INTERVAL[1]
	local padding = 20

	local SCALE = (math.min(width, height) - padding * 2) / domainSize
	love.graphics.push()

	love.graphics.translate(love.graphics.getWidth() / 2, love.graphics.getHeight() / 2)

	love.graphics.scale(SCALE, -SCALE)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setLineWidth(2 / SCALE)

	for _, segment in ipairs(segments) do
		love.graphics.line(segment.start.x, segment.start.y, segment.finish.x, segment.finish.y)
	end

	love.graphics.pop()
end
