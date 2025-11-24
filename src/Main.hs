module Main (main) where

import Types (AppState(..), Coord(..), Tile(..), Terrain(..),
              moveUp, moveDown, moveLeft, moveRight)
import Render (renderWorld)

-- Brick is the library for building TUIs, it provides types for widgets, the main application loop and rendering
import Brick
import Brick.Main (customMainWithDefaultVty, neverShowCursor)
import Brick.Types (BrickEvent(..), Widget)
import Brick.AttrMap (attrMap)
import Brick.Util (on)
import Brick.Widgets.Center (hCenter, vCenter)
import Brick.Widgets.Core (withAttr, hBox)

import qualified Data.Map.Strict as Map
import World (hash, terrainAt)
import Viewport (playerHelper)

-- Vty is the backend renderer used by Brick, like the graphics engine of it all
import qualified Graphics.Vty as V

import Options.Applicative
import Viewport (playerHelperRadius)

-- Config types for user options
data Config = Config
  { cfgViewportW :: Int
  , cfgViewportH :: Int
  , cfgDiscover  :: Int
  , cfgFog       :: Bool
  , cfgSeed      :: Int
  }
  deriving Show


configParser :: Parser Config
configParser = Config
  <$> option auto
        ( long "viewport-w"
       <> short 'w'
       <> metavar "INT"
       <> help "Viewport width (odd number recommended)"
       <> value 101
       <> showDefault )
  <*> option auto
        ( long "viewport-h"
       <> short 'h'
       <> metavar "INT"
       <> help "Viewport height (odd number recommended)"
       <> value 51
       <> showDefault )
  <*> option auto
        ( long "discover"
       <> short 'd'
       <> help "Discovery radius (3 => 3x3 area)"
       <> value 1
       <> showDefault)
  <*> switch
        ( long "no-fog"
       <> help "Disable fog-of-war" )
  <*> option auto
        ( long "seed"
       <> short 's'
       <> metavar "INT"
       <> help "Seed for procedural generation"
       <> value 10
       <> showDefault )

-- Brick identifies widgets by 'types' not strings
-- This is the type we will use to name widgets in our UI
-- It helps the library keep track of focus, clicks, input areas etc
data Name = Name
  deriving (Eq, Ord, Show)

-- AppEvent represents custom events that our application can recieve
-- For example we will later use a 'tick' event for flashing the player's current position
-- Brick delivers these events through a channel we control
data AppEvent = Tick

-- drawUI is responsible for drawing the current screen of the TUI 
-- Brick will call this function every time the screen needs to be updated
-- It recieves the current AppState and must return a list of widgets
drawUI :: AppState -> [Widget Name]
drawUI st =
  [ vBox
      [ statusBar st
      , vCenter (hCenter (vBox (map renderRow (renderWorld st))))
      ]
  ]

statusBar st =
  withAttr (attrName "status")
    (Brick.str $ "[TERRA-TUI]  (Q: Quit)  Pos: "
         ++ show (playerPos st)
         ++ "  Seed: "
         ++ show (worldSeed st))

renderRow :: String -> Widget Name
renderRow s = hBox (map renderChar s)

renderChar :: Char -> Widget Name
renderChar c =
  case c of
    '@' -> withAttr (attrName "player")   (Brick.str [c])
    '~' -> withAttr (attrName "water")    (Brick.str [c])
    '*' -> withAttr (attrName "sand")     (Brick.str [c])
    '.' -> withAttr (attrName "grass")    (Brick.str [c])
    'T' -> withAttr (attrName "forest")   (Brick.str [c])
    '^' -> withAttr (attrName "mountain") (Brick.str [c])
    ' ' -> withAttr (attrName "fog")      (Brick.str [c])
    _   -> Brick.str [c]

-- handleEvent defines how the app reacts to events (kb, m, custom events)
-- In Brick 2.9 the handler does NOT return the new state.
-- The state is kept automatically unless you modify it with put.
handleEvent :: BrickEvent Name AppEvent -> EventM Name AppState ()
handleEvent ev =
  case ev of
    VtyEvent (V.EvKey key _) -> do
      st <- get
      let pos = playerPos st
      case key of
        V.KChar 'q' -> halt
        _ -> do
          let newPos =
                case key of
                  V.KUp     -> moveUp pos
                  V.KDown   -> moveDown pos
                  V.KLeft   -> moveLeft pos
                  V.KRight  -> moveRight pos
                  _         -> pos

          put st { playerPos = newPos }

          let r = appDiscover st
          let coordsToDiscover = playerHelperRadius r newPos
              seed             = worldSeed st
              oldMap           = discovered st

          let newMap =
                foldl
                  (\acc coord ->
                      case Map.lookup coord acc of
                        Just _ -> acc
                        Nothing ->
                          let noise   = hash seed coord
                              terrain = terrainAt noise
                              tile    = Tile coord terrain
                          in Map.insert coord tile acc
                  )
                  oldMap
                  coordsToDiscover

          modify (\s -> s { discovered = newMap })

    _ -> pure ()

-- The App structure defines how the entire behavior of the Brick applciation
app :: App AppState AppEvent Name
app = App {
    appDraw         = drawUI,
    appHandleEvent  = handleEvent,
    appStartEvent   = pure (),                       -- no startup behaviour
appAttrMap = const (attrMap V.defAttr
  [ (attrName "player",   V.brightWhite `on` V.black)

  -- terrain
  , (attrName "water",    V.blue `on` V.black)
  , (attrName "sand",     V.rgbColor 210 180 140 `on` V.black)   -- tan sand
  , (attrName "grass",    V.rgbColor 50 205 50  `on` V.black)    -- medium green
  , (attrName "forest",   V.rgbColor 0 100 0    `on` V.black)    -- deep forest green

  , (attrName "mountain", V.rgbColor 180 180 180 `on` V.black)   -- light gray

  -- fog
  , (attrName "fog",      V.black `on` V.black)
  , (attrName "status", V.brightBlack `on` V.black)
  ]),
    
    appChooseCursor = neverShowCursor
  }

main :: IO AppState
main = do
  cfg <- execParser opts

  let w     = cfgViewportW cfg
      h     = cfgViewportH cfg
      seed  = cfgSeed cfg
      fogOn = not (cfgFog cfg)
      startPos = Coord 0 0

      discSize = cfgDiscover cfg   -- 1 → 3x3, 2 → 5x5

      initialCoords =
        [ Coord (coord_x startPos + dx) (coord_y startPos + dy)
        | dx <- [-discSize .. discSize]
        , dy <- [-discSize .. discSize]
        ]

      initialDisc =
        foldl
          (\acc coord ->
              let noise   = hash seed coord
                  terrain = terrainAt noise
                  tile    = if fogOn then Tile coord terrain else Tile coord Fog
              in Map.insert coord tile acc
          )
          Map.empty
          initialCoords

  let initialState = AppState {
        worldSeed   = seed,
        playerPos   = startPos,
        viewSize    = (w, h),
        discovered  = initialDisc,
        appFog      = fogOn,
        appDiscover = discSize
  }

  (finalState, _) <- customMainWithDefaultVty Nothing app initialState
  pure finalState
  where
    opts = info (configParser <**> helper)
      ( fullDesc
     <> progDesc "terra-tui — procedural terrain explorer"
     <> header   "terra-tui" )

