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

--- ================= METABALLS PRESET ======================

local balls = {
	{ circle = Circle:new(2.5, Vector2:new(-1.8, 0)), speed = 6, velocity = Vector2:new(-1, 1):normalize() },
	{ circle = Circle:new(3.1, Vector2:new(1.8, 0)), speed = 4, velocity = Vector2:new(1, -1):normalize() },
	{ circle = Circle:new(6.4, Vector2:new(3.8, 0)), speed = 6, velocity = Vector2:new(-1, -1):normalize() },
	{ circle = Circle:new(4.2, Vector2:new(5.0, 0)), speed = 4, velocity = Vector2:new(1, 1):normalize() },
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
love.graphics.setBackgroundColor(0, 0, 0, 1)

--- ================= CONTOUR EXTRACTION STATE ===============

local fieldSampler = Sampler:new()
local segments = {}

--- ================= UPDATE ================================

function love.update(dt)
	metaballs:update(dt)

	local samples = fieldSampler:sample2D(equation, CARTESIAN_INTERVAL, CARTESIAN_INTERVAL)

	segments = MarchingSquares:new(samples):extractContour(1, true)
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
	love.graphics.setColor(0.15, 0.15, 0.15, 1)
	love.graphics.setLineWidth(0.5 / SCALE)

	for i = min, max, 1 do
		love.graphics.line(i, min, i, max)
		love.graphics.line(min, i, max, i)
	end

	-- Coordinate axes and border
	love.graphics.setColor(0.3, 0.3, 0.3, 1)
	love.graphics.setLineWidth(1 / SCALE)

	love.graphics.line(min, 0, max, 0)
	love.graphics.line(0, min, 0, max)
	love.graphics.rectangle("line", min, min, domainSize, domainSize)

	-- Contours
	love.graphics.setColor(0.36, 0.89, 0.83, 1)
	love.graphics.setLineWidth(2 / SCALE)

	for _, segment in ipairs(segments) do
		love.graphics.line(segment.start.x, segment.start.y, segment.finish.x, segment.finish.y)
	end

	love.graphics.pop()

	-- Header and footer
	love.graphics.setColor(1, 1, 1, 1)

	love.graphics.draw(headerText, (viewport.width - headerText:getWidth()) / 2, (PADDING - headerText:getHeight()) / 2)

	love.graphics.draw(
		footerText,
		(viewport.width - footerText:getWidth()) / 2,
		viewport.height - PADDING + (PADDING - footerText:getHeight()) / 2
	)

	viewport:finish()
end
