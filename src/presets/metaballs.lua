---@class Metaball
---@field circle Circle
---@field speed number
---@field velocity Vector2
---@field color number[]

---@class Metaballs
---@field balls Metaball[]
---@field interval number[]
local Metaballs = {}
Metaballs.__index = Metaballs

---@param balls Metaball[]
---@param interval number[]
---@return Metaballs
function Metaballs:new(balls, interval)
	return setmetatable({
		balls = balls,
		interval = interval,
	}, self)
end

---@param ball Metaball
function Metaballs:add(ball)
	self.balls[#self.balls + 1] = ball
end

---@param x number
---@param y number
---@return number
function Metaballs:evaluate(x, y)
	local value = 0

	for _, ball in ipairs(self.balls) do
		local dx = x - ball.circle.center.x
		local dy = y - ball.circle.center.y
		local distanceSquared = dx ^ 2 + dy ^ 2

		value = value + ball.circle.radius ^ 2 / (distanceSquared + 1e-6)
	end

	return value
end

local function bounceAxis(position, velocity, radius, min, max)
	if position + radius >= max then
		return max - radius, -math.abs(velocity)
	elseif position - radius <= min then
		return min + radius, math.abs(velocity)
	end

	return position, velocity
end

---@param dt number
function Metaballs:update(dt)
	local min, max = self.interval[1], self.interval[2]

	for _, ball in ipairs(self.balls) do
		ball.circle.center = ball.circle.center + ball.velocity * ball.speed * dt

		local center = ball.circle.center
		local radius = ball.circle.radius

		center.x, ball.velocity.x = bounceAxis(center.x, ball.velocity.x, radius, min, max)

		center.y, ball.velocity.y = bounceAxis(center.y, ball.velocity.y, radius, min, max)
	end
end

---Returns the blended color at a given position.
---@param x number
---@param y number
---@return number[]
function Metaballs:getColorAt(x, y)
	local r, g, b = 0, 0, 0
	local totalWeight = 0

	for _, ball in ipairs(self.balls) do
		local dx = x - ball.circle.center.x
		local dy = y - ball.circle.center.y

		local weight = ball.circle.radius ^ 2 / (dx ^ 2 + dy ^ 2 + 1e-6)

		r = r + ball.color[1] * weight
		g = g + ball.color[2] * weight
		b = b + ball.color[3] * weight

		totalWeight = totalWeight + weight
	end

	if totalWeight == 0 then
		return { 0, 0, 0, 1 }
	end

	return {
		r / totalWeight,
		g / totalWeight,
		b / totalWeight,
		1,
	}
end
return Metaballs
