module Types where

import Data.Map.Strict (Map)
 
-- Creating new data type Coord, takes 2 int coordinate values, derives Eq and Show meaning it can be compared and 'showed' (printed)
data Coord = Coord {coord_x :: Int, coord_y :: Int}
  deriving (Eq, Ord, Show)

-- Creating new data type Terrain, defines the terrain in the world
data Terrain = Water | Sand | Grass | Forest | Mountain | Fog
  deriving (Eq, Show)

-- Creating new data type Tile that combines Terrain with Coord, given Coord (x,y) Terrain is T
data Tile = Tile {
    tileCoord :: Coord,
    tileTerrain :: Terrain
  }
  deriving (Eq, Show)

-- Movement commands using pattern matching, if input looks like Coord x y, assign value to x+1, x-1, etc moveRight, moveLeft, moveUp, moveDown :: Coord -> Coord

moveRight (Coord x y) = Coord (x + 1) y
moveLeft (Coord x y) = Coord (x - 1) y
moveUp (Coord x y) = Coord x (y - 1)
moveDown (Coord x y) = Coord x (y + 1)

-- Mapping symbols to each terrain
terrainChar :: Terrain -> Char
terrainChar t = case t of
  Water     -> '~' 
  Sand      -> '*'
  Grass     -> '.'
  Forest    -> 'T'
  Mountain  -> '^'
  Fog       -> ' '

-- Defining the AppState, which is a complete description of the program at one point in time. Like a snapshot of the game world
-- This is the value that Brick will look at repeatedly to draw and modify in response to events
-- Brick basically, in Haskell function terms is
-- handleEvent :: AppState -> Event -> AppState
data AppState = AppState {
    worldSeed   :: Int,
    playerPos   :: Coord,
    viewSize    :: (Int, Int),
    discovered  :: Map Coord Tile,
    appFog      :: Bool,
    appDiscover :: Int
  }
  deriving (Show, Eq)
