# terra-tui

*A procedural map explorer built to learn and showcase Haskell.*

______________________________________________________________________

## About this Project

`terra-tui` is a minimalist terminal app that lets you explore an infinite, procedurally generated ASCII world.

You spawn in the middle of a small grid in the terminal, represented by your character's symbol, and surrounded by 'terrain symbols'.
You move your character through the arrow keys, and the world is generated around you. The world doesn't exist in memory, its generated as a pure function based on the given seed.

`terra-tui` is my hands-on way of understanding my university's Functional Programming module better. Instead of rewatching lectures and reading notes, I believe the best way to learn a language is to apply it.

Essentially, I asked ChatGPT for some ideas for projects that fit the following critera

1. Easy enough for a beginner in Haskell
1. Utilize Haskell's strengths such that I understand the core concepts of FP rather than some boring todo list app
1. Be portfolio/CV worthy

This project was built to help me:

1. Get comfortable reading and writing Haskell independently
1. Understand core FP logic and purpose
1. Have fun with Haskell instead of putting my head into a brick wall every time I have FP in my timetable

______________________________________________________________________

## Features

- Infinite, deterministic world generation from a seed
- Lazy, on demand terrain creation (no stored map)
- Clean TUI interface built with [`brick`](https://hackage.haskell.org/package/brick)
- Seed reproducibility

______________________________________________________________________

## CLI Options

```bash
terra-tui [OPTIONS]
```

| Option | Description | Default |
| --------------- | -------------------------------------------------------- | ----------------- |
| `--seed, -s` | World seed (integer) | Random on startup |
| `--pos, -p` | Starting position `(x,y)` | `(0,0)` |
| `--view, -v` | Viewport size (`9x9`, `7x7`, etc.) | `9x9` |
| `--terrain, -t` | Terrain generator style (`simple`, `noise`, `clustered`) | `simple` |
| `--legend, -l` | Print terrain legend and exit | — |
| `--help` | Show usage info | — |
| `--version` | Show version | — |

______________________________________________________________________

## Installation

```bash
git clone https://github.com/KinanMaarrawi/terra-tui.git
cd terra-tui
stack build
stack run -- --help
```
