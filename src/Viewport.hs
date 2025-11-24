module Viewport where

import Types
import World

-- buildViewPort function takes in the seed, center coords, width, height of the viewport and outputs a grid of tiles
buildViewPort :: Int -> Coord -> Int -> Int -> [[Tile]]
buildViewPort seed (Coord x y) w h =
  let
    -- Calculating half of the width and height of the viewport, so things render correctly and the window is centered using the div function rather than / as / only works with floating point values
    halfW = (w - 1) `div` 2
    halfH = (h - 1) `div` 2
    
    -- Building a list of all x and y values around the center using halfW and halfH
    xs = [x - halfW .. x + halfW]
    ys = [y - halfH .. y + halfH]
  in
    -- Building the actual viewport using nested loops and the xs and ys lists we made earlier
    [ [ Tile (Coord x' y') (terrainAt (hash seed (Coord x' y')))  | x' <- xs ] | y' <- ys ]

-- Helper function to help discover the adjacent tiles relative to the player's current position
playerHelper :: Coord -> [Coord]
playerHelper (Coord x y) = 
      let offsets = [-1, 0, 1]
      in [ Coord (x + dx) (y + dy) | dx <- offsets, dy <- offsets ]

playerHelperRadius :: Int -> Coord -> [Coord]
playerHelperRadius r (Coord x y) =
  [ Coord (x + dx) (y + dy)
  | dx <- [-r .. r]
  , dy <- [-r .. r]
  ]

