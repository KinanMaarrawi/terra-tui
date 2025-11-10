# terra-tui – Development Plan

This file tracks my learning + build milestones for terra-tui.

______________________________________________________________________

## 🎯 Milestone 0 – Setup & Project Skeleton

**Goal:** Create the structure and build environment.

- [x] Initialize project (`stack new terra-tui simple`)
- [ ] Add dependencies: `brick`, `vty`, `optparse-applicative`, `random`, `text`
- [x] Create modules:
  - [x] `Types`
  - [x] `World`
  - [x] `Viewport`
  - [x] `Render`
  - [x] `Input`
  - [x] `Main`
- [x] Confirm `stack run` compiles empty stub app

🧠 *FP Concepts:*\
Modules, imports/exports, separating pure vs impure code.

______________________________________________________________________

## 🌍 Milestone 1 – Domain Types (Core Model)

**Goal:** Describe everything in the type system.

- [ ] `Coord` type for `(x, y)`
- [ ] `Terrain` ADT for biome types (`Water`, `Sand`, `Grass`, `Forest`, `Mountain`)
- [ ] `Tile` record = coordinate + terrain
- [ ] `AppState` record:
  - [ ] `worldSeed :: Int`
  - [ ] `playerPos :: Coord`
  - [ ] `viewSize :: (Int, Int)`
  - [ ] `flashOn :: Bool`
  - [ ] maybe: `theme`, `terrainStyle`
- [ ] Derive `Eq`, `Show` for debugging
- [ ] Write dummy `AppState` initializer

🧠 *FP Concepts:*\
Algebraic Data Types (ADTs), immutability, type-driven design.

______________________________________________________________________

## 🔢 Milestone 2 – Pure World Generator

**Goal:** Make a function that maps `(seed, coord)` → `Terrain`.

- [ ] Add a deterministic pseudo-random function:
  - Combine seed + coord → integer hash.
  - Map that number into terrain buckets.
- [ ] Verify consistency: same input → same output.
- [ ] Optional: experiment with smoother “clustered” generation later.

🧠 *FP Concepts:*\
Purity, deterministic functions, referential transparency.

______________________________________________________________________

## 🪟 Milestone 3 – Viewport Builder

**Goal:** Build a grid centered on the player.

- [ ] Create function:
  - Input: player position, view size, seed.
  - Output: `[[Tile]]` around the player.
- [ ] Ensure correct coordinate math (centered on player).
- [ ] Test with simple print (no TUI yet).

🧠 *FP Concepts:*\
Recursion, `map`/`zipWith`, laziness, small composable functions.

______________________________________________________________________

## 🧾 Milestone 4 – Rendering (Pure ASCII)

**Goal:** Represent the world as ASCII text.

- [ ] Define pure `terrainToChar` mapping.
- [ ] Define pure `renderViewport`:
  - Takes `[[Tile]]` and produces `[String]` or a `brick` widget layout.
- [ ] Render player position differently (e.g. `@`).
- [ ] Print to terminal just to verify logic.

🧠 *FP Concepts:*\
Pattern matching, pure transformations, separating logic from IO.

______________________________________________________________________

## 🧱 Milestone 5 – Basic TUI Integration (Brick)

**Goal:** Get a static world rendering in a window.

- [ ] Integrate `brick` with `AppState`.
- [ ] Implement:
  - [ ] `drawUI :: AppState -> [Widget Name]`
  - [ ] `appEvent :: AppState -> BrickEvent -> EventM -> Next AppState`
- [ ] Display static grid centered on player.

🧠 *FP Concepts:*\
IO boundary isolation, “state → view” relationship, event-driven loops.

______________________________________________________________________

## 🧭 Milestone 6 – Movement Input

**Goal:** Allow movement and re-render viewport.

- [ ] Handle arrow/WASD keys.
- [ ] Update player position in `AppState`.
- [ ] Recalculate viewport after each move.
- [ ] Add `--view` CLI arg for viewport size.

🧠 *FP Concepts:*\
Pure state transitions, function composition, controlled IO.

______________________________________________________________________

## 🌈 Milestone 7 – Flashing Player Highlight

**Goal:** Add player tile animation via timed events.

- [ ] Add `flashOn :: Bool` to state.
- [ ] Spawn periodic thread (every 1s) → send `Tick` event to `brick` channel.
- [ ] On `Tick`, toggle `flashOn` → trigger re-render.
- [ ] Modify render logic:
  - Player tile background color changes when `flashOn == True`.

🧠 *FP Concepts:*\
Event-driven design, concurrency via messages, purity under the hood.

______________________________________________________________________

## ⚙️ Milestone 8 – CLI Options

**Goal:** Parse command-line arguments with `optparse-applicative`.

- [ ] Implement options:
  - [ ] `--seed`, `--pos`, `--view`, `--terrain`, `--theme`, `--legend`
- [ ] Integrate into initial `AppState`.
- [ ] Add `--help` and `--version`.

🧠 *FP Concepts:*\
Declarative configuration, data modeling for program inputs.

______________________________________________________________________

## 🌄 Milestone 9 – Terrain Styles & Themes

**Goal:** Add variety and polish.

- [ ] Add multiple generator modes (`simple`, `noise`, `clustered`)
- [ ] Add `--theme` support (`ascii`, `color`, `emoji`)
- [ ] Add legend display (symbols explanation)
- [ ] Optionally implement colored output with brick attributes.

🧠 *FP Concepts:*\
Extending pure composition, mapping abstract data → visual representations.

______________________________________________________________________

## 🗂️ Milestone 10 – Portfolio Polish

**Goal:** Make it release-ready.

- [ ] Add README polish (feature table, CLI examples, screenshots/gifs)
- [ ] Add `--save`/`--load` stub (future state serialization)
- [ ] Optimize lazy evaluation / redraw logic
- [ ] Clean up module exports
- [ ] Tag v1.0 release on GitHub

🧠 *FP Concepts:*\
Refactoring, modularization, reproducibility.

______________________________________________________________________

## 🧩 Optional Stretch Goals

- [ ] Height/moisture map system → realistic biomes
- [ ] Zoom levels (change viewport dynamically)
- [ ] Noise-based world generation (use `perlin` or `noise`)
- [ ] Async map pre-generation (explore concurrency)
- [ ] Export current viewport as `.txt` or `.png`

______________________________________________________________________

**Project Focus Recap**

> Learn to express an evolving interactive system *without mutation*,\
> show functional purity applied to something visual,\
> and finish with a portfolio-level FP project that looks cool and feels intentional.
