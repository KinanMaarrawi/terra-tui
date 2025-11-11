module World where

import Types

-- Core function we want to work around is meant to generate the terrain at a given coordinate and world seed. We do not generate the map and store it, the map and world is a determinstic function that is generated as the player explores
-- We can make this big function with the help of some helper functions
-- 1. A hash function which takes the seed, x coord and y coord and turns them into some big Int
-- 2. A function that takes that int, and generates it into some terrain
-- That way, we turn the world into a math equation, given the same seed, x and y coord, you will always get the same terrain and vice versa
-- I'm thinking to actually hash the values by using a poor man's noise function using Sin and Cos or something

terrainAt :: Double -> Terrain
terrainAt n
  | n <  0.20    = Water
  | n <  0.35    = Sand
  | n <  0.70    = Grass
  | n <  0.85    = Forest
  | otherwise    = Mountain

hash :: Int -> Coord -> Double
hash seed (Coord x y) = 
  let
    fx = fromIntegral (x + seed) * 0.2
    fy = fromIntegral (y + seed) * 0.2
  in
    fromIntegral (round (((sin fx + cos fy) + 2) / 4 * 100)) / 100

