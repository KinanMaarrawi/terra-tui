module Main (main) where

import Types (AppState(..), Coord(..), Tile(..), moveUp, moveDown, moveLeft, moveRight)
import Render (renderWorld)

-- Brick is the library for building TUIs, it provides types for widgets, the main application loop and rendering
import Brick
import Brick.Main (customMainWithDefaultVty, neverShowCursor)
import Brick.Types (BrickEvent(..), Widget)
import Brick.AttrMap (attrMap)
import Brick.Util (on)
import Brick.Widgets.Center (hCenter, vCenter)
import Brick.Widgets.Core (withAttr, hBox, str)

import qualified Data.Map.Strict as Map
import World (hash, terrainAt)
import Viewport (playerHelper)

-- Vty is the backend renderer used by Brick, like the graphics engine of it all
import qualified Graphics.Vty as V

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

statusBar :: AppState -> Widget Name
statusBar st =
  withAttr (attrName "status")
    (str $ "[TERRA-TUI]  (Q: Quit)  Pos: "
         ++ show (playerPos st)
         ++ "  Seed: " ++ show (worldSeed st))

renderRow :: String -> Widget Name
renderRow s = hBox (map renderChar s)

renderChar :: Char -> Widget Name
renderChar c =
  case c of
    '@' -> withAttr (attrName "player")   (str [c])
    '~' -> withAttr (attrName "water")    (str [c])
    '*' -> withAttr (attrName "sand")     (str [c])
    '.' -> withAttr (attrName "grass")    (str [c])
    'T' -> withAttr (attrName "forest")   (str [c])
    '^' -> withAttr (attrName "mountain") (str [c])
    ' ' -> withAttr (attrName "fog")      (str [c])
    _   -> str [c]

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

          let coordsToDiscover = playerHelper newPos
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
  let startPos = Coord 0 0
      seed     = 10
      initialDisc =
        foldl
          (\acc coord ->
              let noise   = hash seed coord
                  terrain = terrainAt noise
                  tile    = Tile coord terrain
              in Map.insert coord tile acc
          )
          Map.empty
          (playerHelper startPos)

  let initialState = AppState {
        worldSeed  = seed,
        playerPos  = startPos,
        viewSize   = (101, 51),
        discovered = initialDisc
  }

  -- Use Brick's built-in Vty setup (compatible with Vty 6.4)
  (finalState, _) <- customMainWithDefaultVty Nothing app initialState

  return finalState

