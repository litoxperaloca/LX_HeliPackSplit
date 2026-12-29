# Changelog

All notable changes to **LX Heli Pack Split-Screen Fix**.

## v1.2.1

### Fixed

- Starting the engine with A on the gamepad. It called a function the game does not have, and that also turned off starting with W for the rest of the session as soon as player 1 used a gamepad.

## v1.2.0

### Added

- Rockets on the gamepad: LT launches the selected kind, only in flight (on the ground LT is the brake). Hold it to fire them one after another.
- Holding RT with an empty belt reloads by itself, once per press.
- The vehicle radial menu (D-pad up) adds reload, rocket type and the cockpit map for whoever flies with a gamepad.
- A notice on screen at game start if Heli Pack changed and something of this mod no longer fits. It was only in console.txt.

### Fixed

- "Invert the vertical axis" also inverted forward and back. It now inverts only up and down.
- The cockpit map always followed player 1. It now follows whoever is flying, and player 1's K no longer hides it for player 2.

### Changed

- Who is sitting where is looked up once per tick. With two players it used to be asked dozens of times, with a new function every time.
- All the patches come from one list in a generator: the same text used to be repeated for the five helicopters.

## v1.1.1

### Fixed

- Player 2 can fire the guns with the right trigger. The armed helicopters (Black Hawk, Apache, Kiowa) still looked for the pilot in player 1, so nobody fired when player 2 was flying. Kills now go to whoever is flying, and the sight is drawn on their half of the screen.
- With a gamepad the guns aim with the nose, at the zombie closest to the line of flight. They used to aim wherever the mouse had been left. If player 1 moves the mouse, the mouse aims again.
- Player 1's space bar, R and left click no longer reach a helicopter that player 2 is flying.

## v1.1.0

### Fixed

- Player 2 gets the cockpit panel. It could already fly, but the instruments still asked only about player 1. The panel, its warnings, the camera zoom and the car dashboard now follow whoever is flying, on their half of the screen.
- With player 1 along as a passenger, the pilot is the one at the controls, not the first one on board.

## v1.0.0

First public release on the Steam Workshop and GitHub.

### Included

- Player 2 could not fly at all
- And your helicopter was flown with the other player's controls
- Both sticks now fly, and better than the keyboard
- The layout is yours to choose
- Five helicopters, one set of patches
- Nothing of Heli Pack is redistributed
