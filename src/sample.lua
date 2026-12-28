---Represents a sample of a scalar field.
---@class Sample
---@field value number
---@field x number
---@field y number?
local Sample = {}
Sample.__index = Sample

---@param x number
---@param y number?
---@param value number
---@return Sample
function Sample:new(x, y, value)
	return setmetatable({
		x = x,
		y = y,
		value = value,
	}, self)
end

return Sample
