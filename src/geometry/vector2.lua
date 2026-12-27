--- Represents a vector in two-dimensional space.
---
--- Operations that return a vector create a new
--- instance and leave the input vectors unchanged.
--- The `==` operator compares components for exact equality;
--- `tostring` formats the vector as `Vector2(x, y)`.
---
--- ### Example
--- ```lua
--- local Vector2 = require("src.geometry.vector2")
--- local vector = Vector2:new(3, 4)
--- print(vector:length()) -- 5
--- ```
---@class Vector2
---@field x number Component along the x-axis.
---@field y number Component along the y-axis.
---@operator add(Vector2|number): Vector2
---@operator sub(Vector2|number): Vector2
---@operator mul(Vector2|number): Vector2
---@operator div(Vector2|number): Vector2
---@operator unm: Vector2
local Vector2 = {}
Vector2.__index = Vector2

--- Creates a new Vector2 instance.
---
--- Takes two numeric components. The values are
--- stored without conversion or validation.
---
---@param x number Component along the x-axis.
---@param y number Component along the y-axis.
---@return Vector2 vector New instance.
function Vector2:new(x, y)
	return setmetatable({ x = x, y = y }, self)
end

--- Adds the corresponding components of two vectors.
---
--- A scalar on either side of `+` is added to
--- both components of the vector.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a + Vector2:new(1, 2)) -- Vector2(4, 6)
--- print(2 + a) -- Vector2(5, 6)
--- ```
---@param a Vector2|number Left operand.
---@param b Vector2|number Right operand.
---@return Vector2 sum Component-wise sum.
function Vector2.__add(a, b)
	if type(b) == "number" then
		return Vector2:new(a.x + b, a.y + b)
	elseif type(a) == "number" then
		return Vector2:new(a + b.x, a + b.y)
	end
	return Vector2:new(a.x + b.x, a.y + b.y)
end

--- Subtracts the corresponding components of two vectors.
---
--- Preserves operand order. A scalar on either
--- side of `-` is used for both components.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a - Vector2:new(1, 2)) -- Vector2(2, 2)
--- print(2 - a) -- Vector2(-1, -2)
--- ```
---@param a Vector2|number Left operand.
---@param b Vector2|number Right operand.
---@return Vector2 difference Component-wise difference.
function Vector2.__sub(a, b)
	if type(a) == "number" then
		return Vector2:new(a - b.x, a - b.y)
	elseif type(b) == "number" then
		return Vector2:new(a.x - b, a.y - b)
	end
	return Vector2:new(a.x - b.x, a.y - b.y)
end

--- Multiplies the corresponding components of two vectors.
---
--- A scalar on either side of `*` scales both
--- components. To compute the dot product of two
--- vectors, use `dot`.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a * Vector2:new(1, 2)) -- Vector2(3, 8)
--- print(2 * a) -- Vector2(6, 8)
--- ```
---@param a Vector2|number Left operand.
---@param b Vector2|number Right operand.
---@return Vector2 product Component-wise product.
function Vector2.__mul(a, b)
	if type(a) == "number" then
		return Vector2:new(a * b.x, a * b.y)
	elseif type(b) == "number" then
		return Vector2:new(a.x * b, a.y * b)
	end
	return Vector2:new(a.x * b.x, a.y * b.y)
end

--- Divides the corresponding components of two vectors.
---
--- Preserves operand order. A scalar on either
--- side of `/` is used for both components.
--- Division by zero follows Lua's numeric rules.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(6, 8)
--- print(a / Vector2:new(2, 4)) -- Vector2(3, 2)
--- print(24 / a) -- Vector2(4, 3)
--- ```
---@param a Vector2|number Dividend.
---@param b Vector2|number Divisor.
---@return Vector2 quotient Component-wise quotient.
function Vector2.__div(a, b)
	if type(a) == "number" then
		return Vector2:new(a / b.x, a / b.y)
	elseif type(b) == "number" then
		return Vector2:new(a.x / b, a.y / b)
	end
	return Vector2:new(a.x / b.x, a.y / b.y)
end

--- Compares two vectors for exact equality with `==`.
---
--- Returns true if `a.x == b.x` and `a.y == b.y`.
--- To compare with a tolerance, use `almostEqual`.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a == Vector2:new(3, 4)) -- true
--- print(a == Vector2:new(3, 5)) -- false
--- ```
---@param a Vector2 First vector.
---@param b Vector2 Second vector.
---@return boolean equal True if the corresponding components are equal.
function Vector2.__eq(a, b)
	return a.x == b.x and a.y == b.y
end

--- Negates both components with unary `-`.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, -4)
--- print(-a) -- Vector2(-3, 4)
--- ```
---@param v Vector2 Vector to negate.
---@return Vector2 opposite Vector with both components negated.
function Vector2.__unm(v)
	return Vector2:new(-v.x, -v.y)
end

--- Converts the vector to a string with `tostring`.
---
--- Uses the format `Vector2(x, y)`, with `%g`
--- for each component.
---
--- ### Example
--- ```lua
--- print(tostring(Vector2:new(3, 4.5))) -- Vector2(3, 4.5)
--- ```
---@param v Vector2 Vector to format.
---@return string text String representation of the vector.
function Vector2.__tostring(v)
	return string.format("Vector2(%g, %g)", v.x, v.y)
end

--- Checks whether two vectors are approximately equal.
---
--- The absolute difference for each component must
--- be less than or equal to the tolerance `epsilon`.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(0, 0)
--- local b = Vector2:new(0.125, -0.125)
--- print(a:almostEqual(b)) -- false
--- print(a:almostEqual(b, 0.125)) -- true
--- ```
---@param other Vector2 Vector to compare against.
---@param epsilon? number Absolute tolerance per component; defaults to `1e-6`.
---@return boolean equal True if both differences are within the tolerance.
function Vector2:almostEqual(other, epsilon)
	epsilon = epsilon or 1e-6
	return math.abs(self.x - other.x) <= epsilon and math.abs(self.y - other.y) <= epsilon
end

--- Creates an independent copy of the vector.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- local copy = a:clone()
--- copy.x = 10
--- print(a.x) -- 3
--- ```
---@return Vector2 copy Vector with the same components.
function Vector2:clone()
	return Vector2:new(self.x, self.y)
end

--- Calculates the vector's length using √(x² + y²).
---
--- ### Example
--- ```lua
--- print(Vector2:new(3, 4):length()) -- 5
--- ```
---@return number length Length of the vector.
function Vector2:length()
	return math.sqrt(self.x * self.x + self.y * self.y)
end

--- Calculates the squared length of the vector.
---
--- Uses x² + y² to avoid computing a square root.
---
--- ### Example
--- ```lua
--- print(Vector2:new(3, 4):lengthSquared()) -- 25
--- ```
---@return number lengthSquared Squared length.
function Vector2:lengthSquared()
	return self.x * self.x + self.y * self.y
end

--- Calculates the cross product in two dimensions.
---
--- Returns the determinant `self.x * other.y - self.y * other.x`,
--- which is the z-component of the 3D cross product.
--- Reversing the order of the vectors flips the sign.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a:cross(Vector2:new(1, 2))) -- 2
--- ```
---@param other Vector2 Second vector in the cross product.
---@return number determinant z-component of the cross product.
function Vector2:cross(other)
	return self.x * other.y - self.y * other.x
end

--- Calculates the dot product of two vectors.
---
--- Adds the products of the corresponding components:
--- `self.x * other.x + self.y * other.y`.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a:dot(Vector2:new(1, 2))) -- 11
--- ```
---@param other Vector2 Second vector in the dot product.
---@return number product Dot product.
function Vector2:dot(other)
	return self.x * other.x + self.y * other.y
end

--- Returns a unit vector pointing in the same direction.
---
--- Divides each component by the vector's length.
--- Raises an error if the computed length is zero.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(3, 4)
--- print(a:normalize()) -- Vector2(0.6, 0.8)
--- ```
---@return Vector2 unit Normalized vector.
function Vector2:normalize()
	local len = self:length()
	if len <= 0 then
		error("Impossivel normalizar o vetor", 2)
	end
	return self / len
end

--- Calculates the Euclidean distance to another vector.
---
--- The distance is the length of the difference vector.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(1, 2)
--- print(a:distance(Vector2:new(4, 6))) -- 5
--- ```
---@param other Vector2 Target vector.
---@return number distance Distance between the vectors.
function Vector2:distance(other)
	return (self - other):length()
end

--- Calculates the squared Euclidean distance to another vector.
---
--- Adds the squared differences between corresponding
--- components to avoid computing a square root.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(1, 2)
--- print(a:distanceSquared(Vector2:new(4, 6))) -- 25
--- ```
---@param other Vector2 Target vector.
---@return number distanceSquared Squared distance.
function Vector2:distanceSquared(other)
	return (self - other):lengthSquared()
end

--- Rotates the vector around the origin.
---
--- In Cartesian coordinates with the y-axis pointing up,
--- positive angles rotate counterclockwise.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(1, 0)
--- local rotated = a:rotate(math.pi / 2)
--- print(rotated:almostEqual(Vector2:new(0, 1))) -- true
--- ```
---@param angle number Rotation angle in radians.
---@return Vector2 rotated Rotated vector.
function Vector2:rotate(angle)
	local c = math.cos(angle)
	local s = math.sin(angle)

	return Vector2:new(self.x * c - self.y * s, self.x * s + self.y * c)
end

--- Linearly interpolates between this vector and another.
---
--- Uses `self + (other - self) * t`. At `t = 0`, the
--- result has the components of `self`; at `t = 1`,
--- it has those of `other`. Outside [0, 1], the result is extrapolated.
---
--- ### Example
--- ```lua
--- local a = Vector2:new(0, 0)
--- local b = Vector2:new(4, 8)
--- print(a:lerp(b, 0.5)) -- Vector2(2, 4)
--- print(a:lerp(b, 1.5)) -- Vector2(6, 12)
--- ```
---@param other Vector2 Target vector.
---@param t number Interpolation factor.
---@return Vector2 result Interpolated or extrapolated vector.
function Vector2:lerp(other, t)
	return self + (other - self) * t
end

return Vector2
