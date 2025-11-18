module Render where

import Types

-- Firstly we need to create a function such that when inputted a tile data type, it outputs the corresponding Char
tileToChar :: Tile -> Char
tileToChar tile = terrainChar (tileTerrain tile)

tilesToCharList :: [Tile] -> [Char]
tilesToCharList tiles =
  [ tileToChar tile | tile <- tiles ]

-- renderWorld should do the following in this order
-- 1. extract data (seed, player coords, viewport size) from AppState
-- 2. use the viewport generator to generate [[tile]]
-- 3. use tilesToCharList from above to output [[Char]]
-- 4. convert that to string, to finally output [String]
renderWorld :: AppState -> [String]
renderWorld AppState {
    worldSeed = seed,
    playerPos = coords,
    viewSize = port,
    flashOn = flash
  } = 
    let
      (w, h) = port
      (Coord px py) = coords
      centerX = w `div` 2
      centerY = h `div` 2

      -- 1. Calculate where the viewport starts
      startX = px - centerX
      startY = py - centerY

      -- 2. Calculate where the viewport ends
      endX = px + centerX
      endY = py + centerY

      -- 3. Generate a grid of coordinates
      coordGrid =
        [ [ Coord x y | x <- [startX .. endX] ]
        | y <- [startY .. endY]
        ]

