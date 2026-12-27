local Vector2 = require("src.geometry.vector2")

--- Represents an axis-aligned rectangle (AABB).
---
--- The position gives the minimum x and y coordinates.
--- The width and height are strictly positive.
--- Translating or resizing returns a new instance.
--- `==` compares the position and dimensions for exact equality.
--- `tostring` formats the rectangle as `Rectangle(x, y, width, height)`.
---
--- ### Example
--- ```lua
--- local Rectangle = require("src.geometry.rectangle")
--- local Vector2 = require("src.geometry.vector2")
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:area()) -- 24
--- ```
---@class Rectangle
---@field position Vector2 Corner with the minimum coordinates.
---@field width number Positive width along the x-axis.
---@field height number Positive height along the y-axis.
---@operator add(Vector2|number): Rectangle
---@operator sub(Vector2|number): Rectangle
---@operator mul(number): Rectangle
local Rectangle = {}
Rectangle.__index = Rectangle

--- Creates a new Rectangle instance.
---
--- Raises an error if either dimension is not strictly
--- positive. Clones the position vector so that changes
--- to the original vector do not affect the rectangle.
---
---@param position Vector2 Corner with the minimum coordinates.
---@param width number Positive width of the rectangle.
---@param height number Positive height of the rectangle.
---@return Rectangle rect New instance.
function Rectangle:new(position, width, height)
    assert(width > 0, "Width deve ser positivo")
    assert(height > 0, "Height deve ser positivo")
    return setmetatable({
        position = position:clone(),
        width = width,
        height = height,
    }, self)
end

--- Calculates the rectangle's area by multiplying width by height.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- print(rect:area()) -- 24
--- ```
---@return number area Area in square units.
function Rectangle:area()
    return self.width * self.height
end

--- Calculates the rectangle's perimeter using 2 × (width + height).
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- print(rect:perimeter()) -- 20
--- ```
---@return number perimeter Length of the rectangle's boundary.
function Rectangle:perimeter()
    return self.width * 2 + self.height * 2
end

--- Calculates the center of the rectangle.
---
--- Adds half the width to the x-coordinate and
--- half the height to the y-coordinate of the position.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:center()) -- Vector2(13, 22)
--- ```
---@return Vector2 center Center in Cartesian coordinates.
function Rectangle:center()
    return self.position
        + Vector2:new(
            self.width / 2,
            self.height / 2
        )
end

--- Checks whether a point lies inside the rectangle.
---
--- The point's coordinates must lie strictly between
--- the minimum and maximum bounds on each axis.
--- Points on edges or corners are excluded.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- print(rect:contains(Vector2:new(3, 2))) -- true
--- print(rect:contains(Vector2:new(0, 2))) -- false
--- ```
---@param point Vector2 Point to check.
---@return boolean contains True if the point is inside the rectangle.
function Rectangle:contains(point)
    return point.x > self.position.x
        and point.x < self.position.x + self.width
        and point.y > self.position.y
        and point.y
            < self.position.y + self.height
end

--- Checks whether two rectangles overlap.
---
--- The overlap must have positive length along both
--- axes. Touching only at an edge or a corner does
--- not count.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(0, 0), 6, 4)
--- local overlapping = Rectangle:new(Vector2:new(5, 1), 2, 2)
--- local touching = Rectangle:new(Vector2:new(6, 1), 2, 2)
--- print(rect:intersects(overlapping)) -- true
--- print(rect:intersects(touching)) -- false
--- ```
---@param other Rectangle Rectangle to check against.
---@return boolean intersects True if the overlap has positive area.
function Rectangle:intersects(other)
    return self.position.x
            < other.position.x + other.width
        and self.position.x + self.width > other.position.x
        and self.position.y < other.position.y + other.height
        and self.position.y + self.height
            > other.position.y
end

--- Creates an independent copy of the rectangle.
---
--- The copy keeps the same dimensions and has
--- its own position vector.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- local copy = rect:clone()
--- copy.position.x = 100
--- print(rect.position.x) -- 10
--- ```
---@return Rectangle copy Independent copy.
function Rectangle:clone()
    return Rectangle:new(
        self.position,
        self.width,
        self.height
    )
end

--- Returns the rectangle's dimensions as a new vector.
---
--- The x-component is the width and the y-component is the height.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:size()) -- Vector2(6, 4)
--- ```
---@return Vector2 size Vector containing the width and height.
function Rectangle:size()
    return Vector2:new(self.width, self.height)
end

--- Translates the rectangle without changing its dimensions.
---
--- Adds the offset to the position and returns a new
--- rectangle. A number shifts the rectangle by the
--- same amount along both axes.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect:translate(Vector2:new(5, -2))) -- Rectangle(15, 18, 6, 4)
--- print(rect:translate(2)) -- Rectangle(12, 22, 6, 4)
--- ```
---@param vector2 Vector2|number Per-axis or scalar offset.
---@return Rectangle rect Translated rectangle.
function Rectangle:translate(vector2)
    return Rectangle:new(
        self.position + vector2,
        self.width,
        self.height
    )
end

--- Creates a rectangle from its center and dimensions.
---
--- Finds the position by subtracting half the width
--- from the center's x-coordinate and half the height
--- from its y-coordinate. Both dimensions must be strictly positive.
---
--- ### Example
--- ```lua
--- local rect = Rectangle.fromCenter(Vector2:new(10, 20), 6, 4)
--- print(rect.position) -- Vector2(7, 18)
--- print(rect:center()) -- Vector2(10, 20)
--- ```
---@param center Vector2 Center of the rectangle.
---@param width number Positive width of the rectangle.
---@param height number Positive height of the rectangle.
---@return Rectangle rect Rectangle with the specified center.
function Rectangle.fromCenter(
    center,
    width,
    height
)
    return Rectangle:new(
        Vector2:new(
            center.x - width / 2,
            center.y - height / 2
        ),
        width,
        height
    )
end

--- Compares two rectangles for exact equality with `==`.
---
--- Returns true when both rectangles have the same
--- position coordinates, width, and height.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect == Rectangle:new(Vector2:new(10, 20), 6, 4)) -- true
--- print(rect == Rectangle:new(Vector2:new(10, 20), 6, 5)) -- false
--- ```
---@param a Rectangle First rectangle.
---@param b Rectangle Second rectangle.
---@return boolean equal True if the position and dimensions are equal.
function Rectangle.__eq(a, b)
    return a.width == b.width
        and a.position == b.position
        and a.height == b.height
end

--- Multiplies the rectangle's width and height by a factor.
---
--- Use `rectangle * factor`, with the numeric factor on the right.
--- The factor must be strictly positive: zero produces invalid dimensions.
--- The result is a new rectangle whose minimum-coordinate corner
--- stays in the same place. The original rectangle is unchanged.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- assert(rect * 2 == Rectangle:new(Vector2:new(10, 20), 12, 8))
--- assert(rect * 0.5 == Rectangle:new(Vector2:new(10, 20), 3, 2))
--- assert(rect.width == 6 and rect.height == 4)
--- ```
---@param rect Rectangle Rectangle to resize.
---@param x number Strictly positive scale factor.
---@return Rectangle newRectangle New rectangle with the scaled dimensions.
function Rectangle.__mul(rect, x)
    assert(
        type(x) == "number",
        "O fator deve ser um número"
    )
    assert(
        x >= 0,
        "O fator deve ser um número não negativo"
    )
    return Rectangle:new(
        rect.position,
        rect.width * x,
        rect.height * x
    )
end

--- Converts the rectangle to a string with `tostring`.
---
--- Uses the format `Rectangle(x, y, width, height)`,
--- with `%g` for each number.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(tostring(rect)) -- Rectangle(10, 20, 6, 4)
--- ```
---@param rect Rectangle Rectangle to format.
---@return string text String representation of the rectangle.
function Rectangle.__tostring(rect)
    return string.format(
        "Rectangle(%g, %g, %g, %g)",
        rect.position.x,
        rect.position.y,
        rect.width,
        rect.height
    )
end

--- Translates the rectangle by adding an offset with `+`.
---
--- Equivalent to `a:translate(b)`. The width and height
--- stay the same.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect + Vector2:new(5, -2)) -- Rectangle(15, 18, 6, 4)
--- ```
---@param a Rectangle Rectangle to translate.
---@param b Vector2|number Offset to add.
---@return Rectangle rect Translated rectangle.
function Rectangle.__add(a, b)
    return a:translate(b)
end

--- Translates the rectangle by subtracting an offset with `-`.
---
--- Equivalent to `a:translate(-b)`. The width and height
--- stay the same.
---
--- ### Example
--- ```lua
--- local rect = Rectangle:new(Vector2:new(10, 20), 6, 4)
--- print(rect - Vector2:new(5, -2)) -- Rectangle(5, 22, 6, 4)
--- ```
---@param a Rectangle Rectangle to translate.
---@param b Vector2|number Offset to subtract.
---@return Rectangle rect Translated rectangle.
function Rectangle.__sub(a, b)
    return a:translate(-b)
end

return Rectangle
