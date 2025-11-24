module Render where

import Types
import Viewport

import qualified Data.Map.Strict as Map
import World (hash, terrainAt)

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
    worldSeed  = seed,
    playerPos  = coords,
    viewSize   = port,
    discovered = disc,
    appFog     = fogFlag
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

      -- 3. Use buildViewPort to genreate the viewport
      -- Helper function for generating the viewport
      getTileAt :: Coord -> Tile
      getTileAt c =
        case Map.lookup c disc of
          Just t  -> t
          Nothing ->
            if fogFlag
              then Tile c Fog
              else
                let noise   = hash seed c
                    terrain = terrainAt noise
                in Tile c terrain

      tileGrid =
        [ [ getTileAt (Coord x' y') | x' <- [startX .. endX] ]
        | y' <- [startY .. endY]
        ]

      -- 4. Convert [[Tile]] -> [[Char]]
      charGrid = map tilesToCharList tileGrid

      playerX = px - startX
      playerY = py - startY

      charGridWithPlayer = 
          replace2D playerY playerX '@' charGrid

    in 
      charGridWithPlayer

replace2D :: Int -> Int -> a -> [[a]] -> [[a]]
replace2D row col val grid =
  [ if y == row
      then replace1D col val line
      else line
  | (y, line) <- zip [0..] grid
  ]

replace1D :: Int -> a -> [a] -> [a]
replace1D col val line =
  [ if x == col then val else c
  | (x, c) <- zip [0..] line
  ]

