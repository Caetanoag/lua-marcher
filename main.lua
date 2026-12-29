--- ================= IMPORTS ===============================

local Vector2 = require("src.geometry.vector2")
local MarchingSquares = require("src.marching")
local Sampler = require("src.sampler")
local Circle = require("src.geometry.circle")
local Viewport = require("src.gui.viewport")
local Fonts = require("src.gui.fonts")
local Metaballs = require("src.presets.metaballs")

--- ================= SIMULATION SETTINGS ===================

local CARTESIAN_INTERVAL = { -15, 15 }
local ISOVALUE = 1
local INTERPOLATE = true

--- ================= VIEWPORT SETTINGS =====================

local WORLD_SIZE = 600
local PADDING = 40
local COLORS = {
	background = { 1, 250 / 255, 227 / 255, 1 },
	contour = { 93 / 255, 183 / 255, 222 / 255, 1 },
	text = { 7 / 255, 2 / 255, 13 / 255, 1 },
	grid = { 7 / 255, 2 / 255, 13 / 255, 0.10 },
	axes = { 7 / 255, 2 / 255, 13 / 255, 0.30 },
	border = { 7 / 255, 2 / 255, 13 / 255, 0.50 },
}
--- ================= METABALLS PRESET ======================

local balls = {
	{
		circle = Circle:new(2.5, Vector2:new(-1.8, 0)),
		speed = 6,
		velocity = Vector2:new(-1, 1):normalize(),
		color = { 93 / 255, 183 / 255, 222 / 255, 1 },
	},
	{
		circle = Circle:new(3.1, Vector2:new(1.8, 0)),
		speed = 4,
		velocity = Vector2:new(1, -1):normalize(),
		color = { 224 / 255, 122 / 255, 95 / 255, 1 },
	},
	{
		circle = Circle:new(6.4, Vector2:new(3.8, 0)),
		speed = 6,
		velocity = Vector2:new(-1, -1):normalize(),
		color = { 129 / 255, 178 / 255, 154 / 255, 1 },
	},
	{
		circle = Circle:new(4.2, Vector2:new(5.0, 0)),
		speed = 4,
		velocity = Vector2:new(1, 1):normalize(),
		color = { 155 / 255, 126 / 255, 189 / 255, 1 },
	},
}

local metaballs = Metaballs:new(balls, CARTESIAN_INTERVAL)

local function equation(x, y)
	return metaballs:evaluate(x, y)
end

--- ================= VIEWPORT AND TEXT =====================

local viewport = Viewport:new(WORLD_SIZE, WORLD_SIZE + PADDING * 2)
local footerText = love.graphics.newText(
	Fonts.michroma.medium,
	"Marching Squares | " .. (INTERPOLATE and "Linear Interpolation" or "Midpoint Approach")
)
local headerText =
	love.graphics.newText(Fonts.michroma.medium, string.format("Metaballs: %d | Isovalue: %.1f", #balls, ISOVALUE))
love.graphics.setBackgroundColor(unpack(COLORS.background))

--- ================= CONTOUR EXTRACTION STATE ===============

local fieldSampler = Sampler:new()
local segments = {}

--- ================= UPDATE ================================

function love.update(dt)
	metaballs:update(dt)

	local samples = fieldSampler:sample2D(equation, CARTESIAN_INTERVAL, CARTESIAN_INTERVAL)

	segments = MarchingSquares:new(samples):extractContour(ISOVALUE, INTERPOLATE)
end

--- ================= RENDERING =============================

function love.draw()
	viewport:begin()

	local min, max = CARTESIAN_INTERVAL[1], CARTESIAN_INTERVAL[2]
	local domainSize = max - min
	local SCALE = WORLD_SIZE / domainSize
	local center = viewport:center()

	-- Cartesian coordinate transformation
	love.graphics.push("all")
	love.graphics.translate(center.x, center.y)
	love.graphics.scale(SCALE, -SCALE)

	-- Grid
	love.graphics.setColor(COLORS.grid)
	love.graphics.setLineWidth(0.5 / SCALE)

	for i = min, max, 1 do
		love.graphics.line(i, min, i, max)
		love.graphics.line(min, i, max, i)
	end

	-- Coordinate axes
	love.graphics.setColor(COLORS.axes)
	love.graphics.setLineWidth(1 / SCALE)

	love.graphics.line(min, 0, max, 0)
	love.graphics.line(0, min, 0, max)

	-- Viewport border
	love.graphics.setColor(COLORS.border)
	love.graphics.rectangle("line", min, min, domainSize, domainSize)

	-- -- Contour outline
	-- love.graphics.setColor(COLORS.text)
	-- love.graphics.setLineWidth(3.5 / SCALE)

	-- for _, segment in ipairs(segments) do
	-- 	love.graphics.line(segment.start.x, segment.start.y, segment.finish.x, segment.finish.y)
	-- end

	-- Contour foreground
	love.graphics.setLineWidth(2 / SCALE)

	for _, segment in ipairs(segments) do
		local x = (segment.start.x + segment.finish.x) / 2
		local y = (segment.start.y + segment.finish.y) / 2

		love.graphics.setColor(metaballs:getColorAt(x, y))

		love.graphics.line(segment.start.x, segment.start.y, segment.finish.x, segment.finish.y)
	end
	love.graphics.pop()

	-- Header and footer
	love.graphics.setColor(COLORS.text)

	love.graphics.draw(headerText, (viewport.width - headerText:getWidth()) / 2, (PADDING - headerText:getHeight()) / 2)

	love.graphics.draw(
		footerText,
		(viewport.width - footerText:getWidth()) / 2,
		viewport.height - PADDING + (PADDING - footerText:getHeight()) / 2
	)

	viewport:finish()
end
