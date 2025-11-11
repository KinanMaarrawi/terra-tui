module Render where

import Types

-- Firstly we need to create a function such that when inputted a tile data type, it outputs the corresponding Char
tileToChar :: Tile -> Char
tileToChar tile = terrainChar (tileTerrain tile)

tilesToCharList :: [Tile] -> [Char]
tilesToCharList tiles =
  [ tileToChar tile | tile <- tiles ]
