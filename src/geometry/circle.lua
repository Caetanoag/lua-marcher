local Rectangle = require("src.geometry.rectangle")

--- Represents a circle in two-dimensional space.
---
--- All transformations return a new instance
--- and leave the original circle unchanged.
---
--- ### Example
--- ```lua
--- local Circle = require("src.geometry.circle")
--- local Vector2 = require("src.geometry.vector2")
---
--- local circle = Circle:new(5, Vector2:new(0, 0))
--- print(circle:area())
--- ```
---@class Circle
---@field radius number Positive radius of the circle.
---@field center Vector2 Center in Cartesian coordinates.
---@operator mul(number): Circle
---@operator div(number): Circle
local Circle = {}
Circle.__index = Circle

--- Creates a new Circle instance.
---
--- The radius must be strictly greater than zero.
--- Clones the center vector so that changes to
--- the original vector do not affect the circle.
---
---@param radius number Positive radius of the circle.
---@param center Vector2 Center of the circle.
---@return Circle circle New instance.
function Circle:new(radius, center)
	assert(radius > 0, "O raio deve ser maior que 0")
	return setmetatable({
		radius = radius,
		center = center:clone(),
	}, self)
end

--- Calculates the circle's area using πr².
---@return number area Area in square units.
function Circle:area()
	return math.pi * self.radius * self.radius
end

--- Calculates the circle's perimeter using 2πr.
---@return number perimeter Length of the circle's boundary.
function Circle:perimeter()
	return 2 * math.pi * self.radius
end

--- Calculates the circle's diameter using 2r.
---@return number diameter Diameter of the circle.
function Circle:diameter()
	return 2 * self.radius
end

--- Returns the smallest axis-aligned rectangle
--- that fully contains the circle.
---
--- The rectangle shares the circle's center,
--- and its width and height equal the circle's diameter.
---
--- ### Example
--- ```lua
--- local circle = Circle:new(5, Vector2:new(0, 0))
--- local box = circle:boundingBox()
---
--- print(box.width)  -- 10
--- print(box.height) -- 10
--- ```
---@return Rectangle box Axis-aligned bounding box (AABB).
function Circle:boundingBox()
	return Rectangle:fromCenter(self.center, self.radius * 2, self.radius * 2)
end

--- Creates an independent copy of the circle.
---
--- The copy keeps the same radius and center coordinates
--- and has its own center vector.
---
--- ### Example
--- ```lua
--- local copy = circle:clone()
--- copy.center.x = 100
---
--- -- The original circle's center is unchanged.
--- ```
---@return Circle circle Independent copy.
function Circle:clone()
	return Circle:new(self.radius, self.center)
end

--- Checks whether the circle contains a point.
---
--- The comparison uses the squared distance to avoid
--- computing a square root.
---
--- Condition: d² ≤ r².
---
--- Points on the boundary are included.
---
--- ### Example
--- ```lua
--- local circle = Circle:new(5, Vector2:new(0, 0))
---
--- circle:contains(Vector2:new(3, 0)) -- true
--- circle:contains(Vector2:new(5, 0)) -- true
--- circle:contains(Vector2:new(6, 0)) -- false
--- ```
---@param point Vector2 Point to check.
---@return boolean contains True if the circle contains the point.
function Circle:contains(point)
	return point:distanceSquared(self.center) <= self.radius * self.radius
end

--- Checks whether two circles have any points in common.
---
--- The circles intersect when the distance between their
--- centers is less than or equal to the sum of their radii.
---
--- Condition: d ≤ r₁ + r₂.
---
--- Tangent circles also count as intersecting.
---
--- ### Example
--- ```lua
--- local a = Circle:new(5, Vector2:new(0, 0))
--- local b = Circle:new(5, Vector2:new(10, 0))
--- local c = Circle:new(5, Vector2:new(11, 0))
---
--- a:intersects(b) -- true
--- a:intersects(c) -- false
--- ```
---@param other Circle Circle to check against.
---@return boolean intersects True if the circles intersect.
function Circle:intersects(other)
	return self.center:distance(other.center) <= other.radius + self.radius
end

--- Translates the circle by an offset vector.
---
--- The radius stays the same, and the center shifts by
--- vector addition: C' = C + v.
---
--- This operation leaves the original circle unchanged.
---
--- ### Example
--- ```lua
--- local a = Circle:new(5, Vector2:new(10, 20))
--- local b = a:translate(Vector2:new(3, -5))
---
--- print(b.center.x) -- 13
--- print(b.center.y) -- 15
--- print(b.radius)   -- 5
--- ```
---@param vector2 Vector2 Offset vector.
---@return Circle circle Translated circle.
function Circle:translate(vector2)
	return Circle:new(self.radius, self.center + vector2)
end

--- Compares two circles for exact geometric equality.
---
--- Two circles are equal when they have the same radius
--- and center coordinates.
---
--- The radius comparison uses no numerical tolerance.
---
---@param a Circle First circle.
---@param b Circle Second circle.
---@return boolean equal True if the circles are equal.
function Circle.__eq(a, b)
	return a.center == b.center and a.radius == b.radius
end

--- Scales the circle's radius by multiplying it by a factor.
---
--- The center stays the same.
--- The scale factor must be positive.
---
--- The scalar can be on either side of `*`.
--- The original circle is unchanged.
---
--- ### Example
--- ```lua
--- local a = Circle:new(5, Vector2:new(0, 0))
---
--- local b = a * 2   -- Radius 10
--- local c = 2 * a   -- Radius 10
--- local d = a * 0.5 -- Radius 2.5
--- ```
---@param a Circle|number Left operand.
---@param b Circle|number Right operand.
---@return Circle|nil result Scaled circle.
function Circle.__mul(a, b)
	assert(
		type(a) == "number" or type(b) == "number",
		"Só é possível multiplicar um circulo por um número (operação de escala)"
	)
	if type(a) == "number" then
		return Circle:new(b.radius * a, b.center)
	elseif type(b) == "number" then
		return Circle:new(b * a.radius, a.center)
	end
end

--- Scales the circle's radius by dividing it by a factor.
---
--- The divisor must be strictly greater than zero.
--- The center stays the same.
---
--- This operation leaves the original circle unchanged.
--- Dividing a number by a circle is unsupported.
---
--- ### Example
--- ```lua
--- local a = Circle:new(10, Vector2:new(0, 0))
---
--- local b = a / 2   -- Radius 5
--- local c = a / 0.5 -- Radius 20
--- ```
---@param a Circle Circle to scale.
---@param b number Positive divisor.
---@return Circle result Scaled circle.
function Circle.__div(a, b)
	assert(type(b) == "number" and b > 0, "O divisor deve ser um número positivo")

	return Circle:new(a.radius / b, a.center)
end

--- Returns a string representation of the circle.
---
--- Format: C(x, y), R(r).
---
--- Used primarily for debugging and logging
--- geometric information.
---
--- ### Example
--- ```lua
--- local circle = Circle:new(5, Vector2:new(10, 20))
--- print(circle) -- C(10, 20), R(5)
--- ```
---@param c Circle Circle to format.
---@return string representation String representation of the circle.
function Circle.__tostring(c)
	return string.format("C(%g, %g), R(%g)", c.center.x, c.center.y, c.radius)
end

return Circle
