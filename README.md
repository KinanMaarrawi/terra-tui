# terra-tui

An infinite, procedurally generated world you explore from your terminal, written in Haskell.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
![Haskell](https://img.shields.io/badge/language-Haskell-5e5086)
[![AUR](https://img.shields.io/aur/version/terra-tui)](https://aur.archlinux.org/packages/terra-tui)

<!-- TODO(Kinan): record a short GIF of walking around with fog on, then with --no-fog (e.g. with asciinema + agg, or vhs), save it as docs/demo.gif and uncomment the line below. -->
<!-- ![Walking through the world with fog of war](docs/demo.gif) -->

You are the `@` in the centre of the screen. Move with the arrow keys, and the world reveals itself around you. The map is never stored: every tile is computed from its coordinates and the seed, so the same seed always gives the same world.

## Features

- **Infinite, deterministic world.** Every tile is a pure function of its coordinates and the seed.
- **Fog of war**, on by default. Turn it off with `--no-fog`.
- **Adjustable discovery radius:** reveal 3×3, 5×5 or larger areas as you move.
- **Centred viewport** with configurable width and height.
- **Coloured terrain:** water `~`, sand `*`, grass `.`, forest `T`, mountain `^`.
- **Configured from the command line**, so different seeds and sizes need no code changes.

## Install

From the AUR (Arch Linux):

```bash
yay -S terra-tui
```

From source, with [Stack](https://docs.haskellstack.org/):

```bash
git clone https://github.com/KinanMaarrawi/terra-tui.git
cd terra-tui
stack build
stack install   # puts the terra-tui binary in ~/.local/bin
```

## Usage

```bash
terra-tui [OPTIONS]
```

| Option | Description | Default |
| --- | --- | --- |
| `--seed, -s INT` | World seed | `10` |
| `--viewport-w INT` | Viewport width (odd numbers keep the player centred) | `101` |
| `--viewport-h INT` | Viewport height (odd numbers keep the player centred) | `51` |
| `--discover, -d INT` | Discovery radius: `1` reveals 3×3, `2` reveals 5×5 | `1` |
| `--no-fog` | Disable fog of war | fog on |
| `--help` | Show help | |

Arrow keys move, `q` quits.

```bash
terra-tui --seed 1337                               # a different world
terra-tui --discover 2                              # reveal 5×5 around you
terra-tui --no-fog --viewport-w 121 --viewport-h 61 # see everything, bigger map
```

## How it works

- **The world is a function, not a data structure.** `World.hs` samples coherent noise (from `hsnoise`) at the tile's coordinates, scaled by 0.1 so neighbouring tiles vary smoothly, and maps the value into five terrain bands. Nothing about the world is generated ahead of time or saved.
- **Only what you have seen is stored.** Discovered tiles live in a `Data.Map` keyed by coordinate. Each move adds the tiles inside the discovery radius. With fog on, the renderer draws only those; with fog off, it draws everything in view.
- **The viewport is rebuilt around the player every frame** (`Viewport.hs`), so the player always stays centred and the world scrolls under them.
- **Pure core, thin shell.** Terrain, viewport and discovery logic are pure functions. The `brick`/`vty` event loop in `Main.hs` only handles input and drawing.

One decision I changed along the way: I first used a hand-made "noise" function built from `sin` and `cos`. It worked, but the terrain visibly repeated in waves, so I switched to a proper coherent-noise library.

## Tech stack

Haskell (GHC via Stack), [`brick`](https://hackage.haskell.org/package/brick) and `vty` for the terminal UI, `hsnoise` for noise, `optparse-applicative` for the command line, `containers` for the discovered-tile map.

## Status

Complete for what it set out to do, and published on the AUR as version 1.0.0. I built it to learn Haskell properly during my university's Functional Programming module.

## AI use

I wrote the pure Haskell logic (world generation, viewport, discovery) myself. I used AI help for the `brick`/`vty` UI code, for troubleshooting, and for commit messages.

## Licence

[MIT](LICENSE)
