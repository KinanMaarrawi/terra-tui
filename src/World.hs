module World where

import Types

-- Core function we want to work around is meant to generate the terrain at a given coordinate and world seed. We do not generate the map and store it, the map and world is a determinstic function that is generated as the player explores
-- We can make this big function with the help of some helper functions
-- 1. A hash function which takes the seed, x coord and y coord and turns them into some big Int
-- 2. A function that takes that int, and generates it into some terrain
-- That way, we turn the world into a math equation, given the same seed, x and y coord, you will always get the same terrain and vice versa

terrainAt :: Int -> Terrain
hash :: Int -> Coord -> Int

