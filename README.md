# Lua Marcher

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
![Maintainer](https://img.shields.io/badge/maintainer-caetanoag-blue)
![LuaJIT](https://img.shields.io/badge/LuaJIT-2.x-blue)

A lightweight implementation of the Marching Squares algorithm in
Lua, designed to extract contours from two-dimensional scalar fields
without external library dependencies.

The project includes a real-time metaball simulation built with LÖVE.

![Metaball simulation preview](./assets/preview.png)

## Features

- Reusable Marching Squares implementation.
- Configurable scalar field sampling.
- Custom implicit functions and isovalues.
- Midpoint and linear interpolation.
- Real-time metaball simulation.
- Field-based color blending.
- LuaCATS type annotations.

## Prerequisites

Install [LÖVE](https://love2d.org/) to run the graphical simulation.

## Running the Simulation

Clone the repository:

```bash
git clone https://github.com/caetanoag/lua-marcher
cd lua-marcher
```

Run the simulation:

```bash
love .
```

The simulation starts automatically. No user interaction is required.

## Usage

The core algorithm can be used independently of LÖVE.

```lua
local Sampler = require("src.sampler")
local MarchingSquares = require("src.marching")

local function equation(x, y)
    return x ^ 2 + y ^ 2 - 9
end

local sampler = Sampler:new(0.1)
local samples = sampler:sample2D(equation, { -5, 5 }, { -5, 5 })

local marcher = MarchingSquares:new(samples)
local segments = marcher:extractContour(0, true)
```

Each resulting segment contains two Vector2 objects representing
its endpoints.

## License

This project is distributed under the [MIT License](./LICENSE).
