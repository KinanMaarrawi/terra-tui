# terra-tui

*A procedural terrain explorer and TUI sandbox, built in Haskell.*

---

## About the Project

`terra-tui` is a fully interactive terminal application that lets you explore an infinite, procedurally generated ASCII world.  
The map is not stored in memory — every tile is generated deterministically from a seed, meaning the world is the same every time you revisit it with the same seed.

You play as a simple `@` icon centered in your viewport.  
As you move with the arrow keys, the world reveals itself around you through a discovery system and an optional fog-of-war layer.

This project started as a way to **properly learn Haskell** during my university’s Functional Programming module.  
Rather than building another todo list, the goal was to create something that:

1. **Uses Haskell’s strengths** (purity, laziness, determinism)
2. Helps me truly understand FP concepts
3. Is interesting enough to stay motivated
4. Is portfolio-worthy and clearly demonstrates functional thinking

`terra-tui` began as a learning experiment, but eventually grew into a clean, configurable tool for procedural world exploration in the terminal.

---

## Features

- **Infinite, deterministic world**  
  Every tile is a pure function of its coordinates and seed.

- **Fog of War (toggleable)**  
  Explore the unknown or turn it off for full visibility.

- **Dynamic discovery radius**  
  Reveal 3×3, 5×5, or larger areas around the player based on CLI flags.

- **Centered viewport**  
  The player is always drawn in the center of the screen for easier navigation.

- **True TUI rendering** using  
  [`brick`](https://hackage.haskell.org/package/brick) and `vty`.

- **Colored ASCII terrain**
  - Water (`~`) — blue  
  - Sand (`*`) — tan  
  - Grass (`.`) — light green  
  - Forest (`T`) — deep green  
  - Mountain (`^`) — grey  
  - Fog (` `) — blank  

- **Configurable on startup via CLI**
  No need to edit source code for different seeds or map sizes.

- **Clean quitting**  
  Press `q` to exit without closing your terminal.

---

## ⚙️ CLI Usage

```bash
terra-tui [OPTIONS]
```

---

## Available Options
| Option               | Description                              | Default           |
| -------------------- | ---------------------------------------- | ----------------- |
| `--seed, -s INT`     | World seed (deterministic terrain)       | `10`              |
| `--viewport-w INT`   | Viewport width (odd number recommended)  | `101`             |
| `--viewport-h INT`   | Viewport height (odd number recommended) | `51`              |
| `--discover, -d INT` | Discovery radius. `1 → 3×3`, `2 → 5×5`   | `1`               |
| `--no-fog`           | Disable fog-of-war entirely              | Off (fog enabled) |
| `--help`             | Show help text                           | —                 |


## Examples
Full visibility, large map:
```bash
terra-tui --no-fog --viewport-w 121 --viewport-h 61
```

Dense exploration mode (5x5 reveal):
```bash
terra-tui --discover 2
```

Set a custom seed:
```bash
terra-tui --seed 1337
```

---

## Installation
### Build from source
```bash
git clone https://github.com/KinanMaarrawi/terra-tui.git
cd terra-tui
stack build
stack install # installs the terra-tui binary to ~/.local/bin
```

### AUR
Alternatively, you can use `yay` to install from the AUR, simply enter
```bash
yay -S terra-tui
```

---

## Why This Project Exists
This project helped me 
1. Get comfortable with writing and reading Haskell independently
2. Understand FP concepts through real practical implementation
3. Build something I'm actually proud of, not a react front end CRUD application thats just a calculator
4. Learn vim (first project with vim)

---

## OBLIGATORY AI DISCLAIMER
This project was semi vibe coded. I want to learn Haskell, not Brick or Vty. And I never write my own commit messages anyway. So I used AI for those parts, along with the troubleshooting here and there. But the pure Haskell code and logic was me, no AI.
