local Vector2 = require("src.geometry.vector2")

---
---			1
---[TL]-----------[TR]
--- |               |
--- |               |
--- |               |
--4 |               | 2
--- |               |
--- |               |
--- |               |
---[BL]-----------[BR]
---         3
---
---

local CASES = {
	[0] = {},
	[1] = { { 1, 4 } },
	[2] = { { 4, 3 } },
	[3] = { { 1, 3 } },
	[4] = { { 1, 2 } },
	[5] = { { 4, 2 } },
	[7] = { { 2, 3 } },
}
local AMBIGUOUS_CASES = {
	[6] = {
		[0] = { { 1, 2 }, { 3, 4 } },
		[1] = { { 1, 4 }, { 2, 3 } },
	},
}
for code = 0, 7 do
	if CASES[code] then
		CASES[15 - code] = CASES[code]
	end
end
AMBIGUOUS_CASES[9] = {
	[0] = AMBIGUOUS_CASES[6][1],
	[1] = AMBIGUOUS_CASES[6][0],
}
---Implementation of the Marching Squares
---algorithm as a reusable class
---@class MarchingSquares
---@field samples Sample[][]
local MarchingSquares = {}
MarchingSquares.__index = MarchingSquares

---Marching Squares class constructor
---@param samples Sample[][]
---@return MarchingSquares
function MarchingSquares:new(samples)
	return setmetatable({ samples = samples }, self)
end

---Classifies the grid and separate the values into two groups.
---`1` represents greater or equal than the target
---`0` represents lesser than the target
---@param target number
---@return number[][]
function MarchingSquares:classifySamples(target)
	local result = {}

	for y = 1, #self.samples do
		result[y] = {}
		for x = 1, #self.samples[1] do
			result[y][x] = self.samples[y][x].value >= target and 1 or 0
		end
	end
	return result
end
---@param classifiedSamples number[][]
---@return integer[][]
function MarchingSquares:encodeCells(classifiedSamples)
	local result = {}
	for y = 1, #classifiedSamples - 1 do
		result[y] = {}
		for x = 1, #classifiedSamples[1] - 1 do
			local tl = classifiedSamples[y][x]
			local tr = classifiedSamples[y][x + 1]
			local bl = classifiedSamples[y + 1][x]
			local br = classifiedSamples[y + 1][x + 1]

			result[y][x] = tl + 2 * bl + 4 * tr + 8 * br
		end
	end
	return result
end
---Returns the start and finish of an edge based on the
---identifier and coordinates
---@param x integer Cell column
---@param y integer Cell row
---@param edge integer Cell edge identifier
---@return Sample start
---@return Sample finish
function MarchingSquares:getEdgePoints(x, y, edge)
	local tl = self.samples[y][x]
	local tr = self.samples[y][x + 1]
	local bl = self.samples[y + 1][x]
	local br = self.samples[y + 1][x + 1]
	local a, b
	if edge == 1 then
		a, b = tl, tr
	elseif edge == 2 then
		a, b = tr, br
	elseif edge == 3 then
		a, b = bl, br
	elseif edge == 4 then
		a, b = tl, bl
	else
		error(string.format("[ERROR] Invalid edge identifier %s", edge), 2)
	end
	return a, b
end

---@class Segment
---@field start Vector2
---@field finish Vector2

---@param x integer Cell column
---@param y integer Cell row
---@param edge integer Edge identifier
---@return Vector2
function MarchingSquares:getEdgeMidpoint(x, y, edge)
	local a, b = self:getEdgePoints(x, y, edge)
	return Vector2:new((a.x + b.x) / 2, (a.y + b.y) / 2)
end

local function lerp(v1, v2, t)
	return (1 - t) * v1 + t * v2
end
function MarchingSquares:getEdgeLinearPoint(x, y, edge, isovalue)
	local start, finish = self:getEdgePoints(x, y, edge)
	local t = (isovalue - start.value) / (finish.value - start.value)
	return Vector2:new(lerp(start.x, finish.x, t), lerp(start.y, finish.y, t))
end
---@param target number
---@param linear? boolean
---@return Segment[]
function MarchingSquares:extractContour(target, linear)
	linear = linear or false
	local classified = self:classifySamples(target)
	local encoded = self:encodeCells(classified)
	local segments = {}

	for y = 1, #encoded do
		for x = 1, #encoded[1] do
			local cell = encoded[y][x]
			local configuration = CASES[cell]
			if configuration then
				for _, pair in ipairs(configuration) do
					local startEdge = pair[1]
					local endEdge = pair[2]
					local start, finish
					if linear then
						start = self:getEdgeLinearPoint(x, y, startEdge, target)
						finish = self:getEdgeLinearPoint(x, y, endEdge, target)
					else
						start = self:getEdgeMidpoint(x, y, startEdge)
						finish = self:getEdgeMidpoint(x, y, endEdge)
					end

					segments[#segments + 1] = {
						start = start,
						finish = finish,
					}
				end
			end
		end
	end

	return segments
end
return MarchingSquares
