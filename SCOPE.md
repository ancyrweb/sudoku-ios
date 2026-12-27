# Sudoku — Product Scope (rough sketch)

A personal toy project: a Sudoku game for my iPhone, iPad and MacBook Pro.
No App Store release, no monetization, no accounts. The goal is a pleasant
game that I enjoy using, and a fun thing to build.

Tech direction: native SwiftUI multiplatform app, with the game logic in a separate Swift package.

---

## 0. MVP

Goal: **play a generated puzzle from start to finish on my iPad.** This is the
smallest version that's actually playable. Everything else in this document builds on it.

### In the MVP
- **Platform: iPad only.** Built as a SwiftUI app so iPhone and Mac can be added
  later without a rewrite.
- **Grid:** 9×9 grid with clear 3×3 box borders. The givens look different from my
  entries and can't be edited.
- **Input:** tap a cell to select it. Tap an on-screen number pad to enter a digit,
  and an erase button to clear it.
- **Row / column / box highlighting** around the selected cell (see 1.5).
- **Generator:** produces puzzles with exactly one solution.
- **Rough difficulty:** Easy / Medium / Hard, set by how many digits are removed
  (approximate; real grading comes later).
- **New game:** pick a difficulty. Ask to confirm if a puzzle is in progress.
- **Solved detection:** a small "solved" moment when the grid is complete and correct.
- **Resume game:** the current puzzle survives closing the app (see 1.7).

### Not in the MVP (next, roughly in this order)
1. Notes (1.3), which become important for Medium/Hard puzzles
2. Same-digit highlighting (1.4)
3. Conflict feedback (1.6)
4. Real difficulty grading by solving technique (1.1 / 1.2)
5. iPhone and Mac, including Mac keyboard input

---

## 1. Core features (v1)

### 1.1 Difficulty levels
- Three levels: **Easy / Medium / Hard** (Expert may come later).
- I pick a level when starting a new game.
- The level matches how hard the puzzle actually feels to solve, not only how many
  digits it starts with (see 1.2).

### 1.2 Puzzle generator
- Puzzles are generated in the app, not loaded from a fixed list.
- Every generated puzzle has **exactly one solution**.
- The generator produces a puzzle that fits the chosen difficulty level.
- Generating a puzzle is fast enough that starting a new game doesn't feel slow
  (target: under about a second).

### 1.3 Notes (pencil marks)
- I can switch between **digit mode** and **notes mode**.
- In notes mode, entering a digit adds it to the selected cell as a small mark, or
  removes it if it's already there.
- A cell can hold any combination of notes 1–9, shown in a 3×3 layout inside the cell.
- Entering a real digit in a cell hides that cell's notes.
- Lets me rule out impossible candidates while I reason.

### 1.4 Same-digit highlighting
- When I select a cell that contains a digit (given or entered), every other cell
  holding that digit is highlighted.
- Notes containing that digit are highlighted too: the matching small mark is emphasized.
- Selecting an empty cell highlights no digit. Tapping the number pad doesn't
  trigger highlighting.
- Helps me see at a glance where a digit is already placed and where it can still go.

### 1.5 Row / column / box highlighting
- When I select a cell, its row, column and 3×3 box are lightly highlighted.
- The selected cell itself is highlighted more strongly.
- Shows me the cells that constrain the one I'm working on.

### 1.6 Conflict feedback
- If a digit I enter duplicates the same digit already in its row, column or box,
  the conflicting cells are flagged (for example, in red).
- The app never compares my entries against the solution: a wrong digit with no
  visible conflict is not flagged.
- The flag disappears as soon as the conflict is resolved.

### 1.7 Resume game
- If I close or quit the app, the current puzzle is saved: the givens, my entries,
  my notes and the difficulty.
- When I reopen the app, I'm back in that puzzle exactly as I left it.
- Saved locally on each device (no sync between devices in v1).

---

## 2. Basics that are implied (needed to play at all)

- Show the 9×9 grid with clear 3×3 box borders.
- The given (starting) digits look different from my entries and can't be edited.
- Select a cell; enter or erase a digit.
- Input fits each device:
  - iPhone / iPad: tap a cell, tap a number pad.
  - Mac: click or arrow keys to move, keys 1–9 to enter, Delete/Backspace to erase,
    a key to toggle notes mode.
- Start a new game (choose a difficulty). If a puzzle is in progress, ask me to
  confirm first, since the current puzzle will be lost.
- Detect when the puzzle is solved and show a small "solved" moment.

---

## 3. Ideas for later (not in v1)

- Expert difficulty
- Undo / redo
- Auto-cleanup of notes (placing a digit removes it from notes in its row, column
  and box)
- Timer
- Hints (reveal a cell, or explain the next logical step)
- Sync between my devices through iCloud (needs a paid Apple Developer account)
- Statistics (games solved, best times per difficulty)
- Daily puzzle
- Apple Pencil handwriting input on iPad
- Themes / dark-mode tuning

## 4. Explicitly out of scope

- App Store release, accounts, ads, in-app purchases
- Multiplayer / Game Center leaderboards
- Sudoku variants (Killer, 6×6, 16×16, …)
- Android, web
