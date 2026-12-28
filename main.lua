local Vector2 = require("src.geometry.vector2")
local MarchingSquares = require("src.marching")
local Sampler = require("src.sampler")
local Circle = require("src.geometry.circle")
local Viewport = require("src.gui.viewport")
local Fonts = require("src.gui.fonts")

local WORLD_SIZE = 600
local PADDING = 40

local viewport = Viewport:new(WORLD_SIZE, WORLD_SIZE + PADDING * 2)

local headerText = love.graphics.newText(Fonts.michroma.medium, "Metaballs")

local footerText = love.graphics.newText(Fonts.michroma.medium, "Marching Squares")

love.graphics.setBackgroundColor(0, 0, 0, 1)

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

local function bounceAxis(position, velocity, radius, min, max)
	if position + radius >= max then
		return max - radius, -math.abs(velocity)
	elseif position - radius <= min then
		return min + radius, math.abs(velocity)
	end

	return position, velocity
end
function love.update(dt)
	for _, ball in ipairs(balls) do
		local center = ball.circle.center
		local radius = ball.circle.radius

		center.x, ball.velocity.x =
			bounceAxis(center.x, ball.velocity.x, radius, CARTESIAN_INTERVAL[1], CARTESIAN_INTERVAL[2])

		center.y, ball.velocity.y =
			bounceAxis(center.y, ball.velocity.y, radius, CARTESIAN_INTERVAL[1], CARTESIAN_INTERVAL[2])
		ball.circle.center = ball.circle.center + ball.velocity * ball.speed * dt
	end
	samples = fieldSampler:sample2D(metaBallEquation, CARTESIAN_INTERVAL, CARTESIAN_INTERVAL)

	segments = MarchingSquares:new(samples):extractContour(1, true)
end
function love.draw()
	viewport:begin()

	local min, max = CARTESIAN_INTERVAL[1], CARTESIAN_INTERVAL[2]
	local domainSize = max - min
	local SCALE = WORLD_SIZE / domainSize
	local center = viewport:center()

	love.graphics.push("all")
	love.graphics.translate(center.x, center.y)
	love.graphics.scale(SCALE, -SCALE)

	love.graphics.setColor(0.15, 0.15, 0.15, 1)
	love.graphics.setLineWidth(0.5 / SCALE)

	for i = min, max, 1 do
		love.graphics.line(i, min, i, max)
		love.graphics.line(min, i, max, i)
	end
	love.graphics.setColor(0.3, 0.3, 0.3, 1)
	love.graphics.setLineWidth(1 / SCALE)

	love.graphics.line(min, 0, max, 0)
	love.graphics.line(0, min, 0, max)
	love.graphics.rectangle("line", min, min, domainSize, domainSize)

	love.graphics.setColor(0.36, 0.89, 0.83, 1)
	love.graphics.setLineWidth(2 / SCALE)

	for _, segment in ipairs(segments) do
		love.graphics.line(segment.start.x, segment.start.y, segment.finish.x, segment.finish.y)
	end

	love.graphics.pop()

	love.graphics.setColor(1, 1, 1, 1)

	love.graphics.draw(headerText, (viewport.width - headerText:getWidth()) / 2, (PADDING - headerText:getHeight()) / 2)

	love.graphics.draw(
		footerText,
		(viewport.width - footerText:getWidth()) / 2,
		viewport.height - PADDING + (PADDING - footerText:getHeight()) / 2
	)

	viewport:finish()
end
