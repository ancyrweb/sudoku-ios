# Sudoku — MVP Stories

Stories for the MVP defined in [SCOPE.md](SCOPE.md#0-mvp), in build order.

The stories describe **what the player can do and how the game behaves**, never how a
particular interface shows it. Every story must be playable through any front end: the
iPad app, or a command-line interface.

Size: **S** = an evening, **M** = a couple of sessions, **L** = more.

---

## S1 — Read a puzzle  ·  S

> As a player, I want to see the puzzle I'm solving,
> so that I know which digits are given and which cells I still have to fill.

**Acceptance criteria**
- A game holds a 9×9 grid of cells, grouped into rows, columns and 3×3 boxes.
- Each cell is either empty, a given (part of the puzzle), or filled by the player.
- The player can always tell givens apart from their own digits.
- For now the game starts from a fixed sample puzzle.

---

## S2 — Focus on a cell and its constraints  ·  S

> As a player, I want to focus on one cell and see everything that constrains it,
> so that I can reason about which digit goes there.

**Acceptance criteria**
- The player can focus any cell, given or not, and move the focus to another cell.
- For the focused cell, the game knows its **peers**: the other cells in the same row,
  column and box (always 20 cells).
- The player can tell the focused cell and its peers apart from the rest of the grid.
- Focusing a cell never changes the puzzle.

---

## S3 — Fill and clear cells  ·  S

> As a player, I want to put a digit in a cell, change it, or clear it,
> so that I can work my way through the puzzle.

**Acceptance criteria**
- The player can place a digit 1–9 in a non-given cell. This replaces any digit
  they placed there before.
- The player can clear a digit they placed.
- Givens can never be changed or cleared. An attempt is refused, and the grid is unchanged.
- The game accepts any digit in a non-given cell, even one that breaks the rules.
  It gives no feedback about mistakes (that comes after the MVP).

---

## S4 — Finish a puzzle  ·  S

> As a player, I want the game to recognise when I've solved the puzzle,
> so that I get a sense of completion.

**Acceptance criteria**
- The puzzle is solved when every cell holds a digit and no row, column or box
  contains the same digit twice.
- The moment the last correct digit is placed, the player is told the puzzle is solved.
- A solved game is over: the grid can no longer be changed.
- A full grid that breaks the rules is simply not solved. The game doesn't say where
  the error is.

---

## S5 — Get a fresh puzzle every time  ·  L

> As a player, I want each game to be a new puzzle with exactly one solution,
> so that I never run out of puzzles and each one can be solved by logic alone.

**Acceptance criteria**
- New games use a newly generated puzzle instead of the fixed sample.
- Every generated puzzle has exactly one solution.
- Two games in a row are, in practice, never the same puzzle.
- A new puzzle is ready in about a second or less, and the game stays responsive
  while it is being prepared.

---

## S6 — Choose how hard to play  ·  M

> As a player, I want to start a new game at Easy, Medium or Hard,
> so that I can play at the level I'm in the mood for.

**Acceptance criteria**
- At any time, the player can start a new game and choose Easy, Medium or Hard.
- Harder levels start with fewer givens (rough targets, to tune by playing):
  Easy ~40, Medium ~33, Hard ~27.
- The player can always see the difficulty of the current game.
- If the current game is in progress (at least one digit placed, not solved), the
  player must confirm before it is replaced. Backing out keeps the current game as is.
- An untouched or solved game is replaced without confirmation.

---

## S7 — Pick up where I left off  ·  M

> As a player, I want my current game to still be there when I come back,
> so that I can solve a puzzle over several sessions.

**Acceptance criteria**
- Progress is kept automatically. The player never has to save.
- Coming back after quitting, or after the app was closed by the system or the
  device restarted, the game is exactly as it was: the same puzzle, the player's
  digits, the difficulty and whether it was solved.
- On the very first launch, with nothing to resume, an Easy game starts.
- If the saved game can't be read, it is dropped and an Easy game starts. The game
  never fails because of it.
- Progress lives on the device; no sync.

---

## How the stories are built

These are technical guidelines, not part of the stories themselves.

- **Layers.** The engine holds the grid, the rules, the solver and the generator. The
  game layer holds the session: commands, solved state and progress. Front ends
  (the iPad app and the CLI) only translate input into commands and show the state.
- **Dependencies only point down:** front end → game → engine. Only the iPad app
  knows about SwiftUI.
- **Done means:**
  - the behaviour is covered by tests on the engine and game layers
  - the acceptance test (a whole game through the public API) shows the story's
    criteria in action
  - it is playable from the iPad app and from the CLI
- **The CLI** is the proof that the boundary holds. It is also a dev tool, for
  example to time the generator and check how many givens it produces. It arrived
  with S4 (a fully playable sample puzzle) and grows with the following stories.

## Decisions taken

- **S4:** a solved game can no longer be changed.
- **S6:** an untouched or solved game is replaced without confirmation.
- **S7:** the first launch starts an Easy game directly.
