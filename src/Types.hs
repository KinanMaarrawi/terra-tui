module Types where

-- Creating new data type Coord, takes 2 int coordinate values, derives Eq and Show meaning it can be compared and 'showed' (printed)
data Coord = Coord {coord_x :: Int, coord_y :: Int}
  deriving (Eq, Show)

-- Creating new data type Terrain, defines the terrain in the world
data Terrain = Water | Sand | Grass | Forest | Mountain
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
moveUp (Coord x y) = Coord x (y + 1)
moveDown (Coord x y) = Coord x (y - 1)

-- Mapping symbols to each terrain
terrainChar :: Terrain -> Char
terrainChar t = case t of
  Water     -> '~' 
  Sand      -> '@'
  Grass     -> '.'
  Forest    -> 'T'
  Mountain  -> '^'


