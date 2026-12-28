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
- Harder levels never start with more givens than easier ones (to tune by playing):
  Easy at least 36, Medium at least 28, Hard as few as the puzzle allows. (Until S11
  the givens were the whole level, with rough targets of Easy ~40, Medium ~33,
  Hard ~27.)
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
- On the very first launch, with nothing to resume, an Easy game starts. (Since S16,
  a front end that welcomes the player lets them pick the level instead.)
- If the saved game can't be read, it is dropped and an Easy game starts. The game
  never fails because of it.
- Progress lives on the device; no sync.

---

# After the MVP

Stories S8–S11 come from the "Not in the MVP" list in [SCOPE.md](SCOPE.md#0-mvp), in
build order. Later stories come from its "Ideas for later".

---

## S8 — Take notes  ·  M

> As a player, I want to jot down which digits could still go in a cell,
> so that I can rule out candidates as I reason, especially on harder puzzles.

**Acceptance criteria**
- In any empty, non-given cell, the player can add or remove any of the digits 1–9 as a
  note. A cell can hold any combination of notes.
- The player can switch between placing digits and taking notes, and always knows
  which of the two they are doing.
- Notes are only reminders: they never count as digits and never solve the puzzle.
  The game never compares them with the solution (see S21 for what it does refuse).
- Placing a digit in a cell hides its notes; clearing the digit brings them back.
  Notes can't be changed while a digit sits in the cell.
- Clearing a cell that holds no digit removes its notes.
- Givens never have notes. Once the puzzle is solved, notes can no longer change.
- A game with notes but no digits counts as in progress (S6): starting over asks first.
- Notes are kept with the rest of the progress (S7). Games saved before notes existed
  still resume, with no notes.

---

## S9 — Spot every instance of a digit  ·  S

> As a player, I want to see at a glance every place a digit already appears,
> so that I can tell where it can still go.

**Acceptance criteria**
- When the focused cell holds a digit (given or placed), every other cell holding the
  same digit stands out, and so does that digit in every cell's notes.
- Focusing an empty cell highlights no digit. Choosing a digit to place doesn't
  highlight anything by itself.
- When the focused cell's digit changes or is cleared, the highlighting follows
  immediately.
- This comes on top of the focused cell's row, column and box (S2); both can be told
  apart.

---

## S10 — See conflicts  ·  S

> As a player, I want to see when a digit repeats in a row, column or box,
> so that I catch an obvious mistake before building on it.

**Acceptance criteria**
- When a digit appears more than once in a row, column or box, every cell holding it
  in that unit is flagged, givens included.
- A flag disappears as soon as the conflict is resolved (digit changed or cleared).
- The game never compares the player's digits with the solution: a wrong digit with
  no repeat in its row, column or box is not flagged.
- Notes are never flagged.

---

## S11 — Levels that match how hard a puzzle feels  ·  L

> As a player, I want Easy, Medium and Hard to reflect the reasoning a puzzle needs,
> not just how many digits it starts with, so that each level feels distinct.

**Acceptance criteria**
- Every puzzle is rated by the hardest solving technique it needs when solved by
  logic alone, without guessing:
  - **Easy:** naked and hidden singles only
  - **Medium:** also pointing pairs and box/line reduction, naked and hidden pairs
  - **Hard:** also naked and hidden triples, and X-Wing
- A puzzle offered at a level can be solved with that level's techniques, and needs at
  least one technique of that level (a Hard puzzle is never secretly Easy).
- Puzzles that can't be solved without guessing are never offered.
- A new puzzle is still ready in about a second, and the game stays responsive.
- Games already saved keep the level they were started at.

---

## S12 — Hear what I do  ·  S

> As a player, I want a short sound when I act on the grid,
> so that each move feels acknowledged without my having to look for it.

**Acceptance criteria**
- Focusing another cell, placing a digit, adding or removing a note, and clearing a
  cell each make a short sound. The four can be told apart by ear.
- An action the game refuses makes no sound.
- Sounds never get in the way: they don't stop other audio that is playing, and they
  stay quiet when the device is silenced.
- The game plays exactly the same without sound.

---

## S13 — Get a hint  ·  S

> As a player, I want the game to reveal one digit when I'm stuck,
> so that I can get going again without giving up on the puzzle.

**Acceptance criteria**
- Until the puzzle is solved, the player can ask for a hint at any time: the game puts
  the right digit in one cell, and the player can tell which.
- The cell is picked at random among the empty ones. When none is empty (the grid is
  full but wrong somewhere), it is picked among the cells holding a wrong digit, which
  is replaced.
- A revealed digit is like one the player placed: it can be changed or cleared, it
  counts as progress (S6) and it is kept with the rest (S7).
- A hint can place the last digit, which solves the puzzle (S4).
- Hints are the only time the game uses the solution. Without one, a wrong digit is
  still never pointed out (S10).

---

## S14 — Let the game finish the puzzle  ·  S

> As a player, I want the game to solve the puzzle when I've had enough,
> so that I can watch the solution unfold instead of walking away from it.

**Acceptance criteria**
- Until the puzzle is solved, the player can ask the game to solve it. The game then
  reveals the right digit in each remaining cell, one after the other, as with
  repeated hints (S13): empty cells first, then any wrong digit.
- The player must always confirm first, even on an untouched game, because the game
  ends there. Backing out keeps the game as is.
- While the solution unfolds, the player can't change the grid or start a new game.
- The result is a solved game like any other (S4).
- Whatever was revealed is kept (S7), even if the player leaves part-way.

---

## S15 — See how long I've been playing  ·  S

> As a player, I want to see how long I've spent on the current game,
> so that I know how I'm doing and can try to do better next time.

**Acceptance criteria**
- Every game keeps the time the player has spent on it, starting from zero, and the
  player can always see it.
- Time only counts while the player is in the game: not while they are away from it,
  nor while a puzzle is being prepared or the game is solving it (S14).
- When the puzzle is solved the time stops for good, and stays visible.
- The time is kept with the rest of the progress (S7). Games saved before it existed
  resume from zero.
- Time alone isn't progress: a game the player only looked at is still replaced
  without confirmation (S6).

---

## S16 — Be welcomed  ·  S

> As a player, I want to be welcomed when I open the game and choose what to do,
> so that I resume or start over on my own terms.

**Acceptance criteria**
- Opening the game, the player is welcomed and chooses between continuing the saved
  game and starting a new one at Easy, Medium or Hard.
- Continuing is only offered when there is an unsolved saved game. The player sees its
  level and the time spent on it before deciding, and gets it back exactly as it was
  (S7).
- Starting a new game from there follows S6: the player must confirm if the saved game
  is in progress.
- With nothing to continue, as on the very first launch, the player just picks a level.
- From a game, the player can go back to the welcome at any time. Nothing is lost, and
  the time stops counting while they are there (S15).

---

## S17 — Know what I'm playing  ·  S

> As a player, I want to see which version of the game I have and who made it,
> so that I know what I'm playing.

**Acceptance criteria**
- From the welcome, the player can read the game's name, its version and its author.
- Reading it changes nothing in the saved game.

---

## S18 — Learn a solving technique  ·  L

> As a player, I want the game to teach me a solving technique and let me practise it,
> so that I get better at solving puzzles by logic.

**Acceptance criteria**
- The player can follow a lesson on a technique at any time, without touching their
  saved game. The first lesson teaches the **naked single**: a cell whose row, column
  and box already hold eight different digits, so only one digit can go there.
- A lesson goes step by step: it explains the technique in words, then shows it on a
  board (which cell, and which digits its row, column and box rule out), then gives
  the player exercises.
- In an exercise the player places the digit of a naked single. The first exercise
  points at the cell; in the next ones the player finds a cell themselves, and any
  naked single on the board is a right answer.
- Every answer gets a reply that says why:
  - right: which digits the cell sees in its row, column and box
  - the cell already holds a digit
  - the cell still has several candidates, and which
  - the digit is already in the cell's row, column or box, and where
  - the exercise is about another cell
- A wrong answer can be tried again and counts as a mistake. The player can't move on
  from an exercise until it is solved.
- The lesson ends after the last exercise and tells the player how many mistakes they
  made. Boards are different each time the lesson is followed.

---

## S19 — Keep track of what I've learnt  ·  S

> As a player, I want one place that lists the lessons and shows which ones I've
> learnt, so that I know where I stand and what to learn next.

**Acceptance criteria**
- The player can see every lesson there is, and for each one whether they have learnt
  it. Lessons are followed from there.
- A lesson is learnt once the player has gone through it to the end. Leaving it
  part-way changes nothing.
- For a learnt lesson, the player also sees how many times they completed it and the
  fewest mistakes they made in one go.
- Following a lesson again adds to its record and keeps the best go.
- The player sees how many lessons they have learnt out of how many there are.
- What was learnt is kept on the device, like the saved game (S7), and independently
  of it: starting a new game changes nothing. If it can't be read, it is dropped and
  the player starts from nothing learnt.

---

## S20 — Learn from the whole handbook  ·  L

> As a player, I want every technique of the handbook among the lessons,
> so that I can read about any of them and work my way up to the hardest.

**Acceptance criteria**
- The lessons are those of the handbook of solving techniques: one lesson per section,
  grouped by chapter and in the handbook's order, from notation and singles to chains,
  uniqueness and almost locked sets.
- The player sees the chapters and their lessons, and for each chapter how many of its
  lessons they have learnt.
- A lesson is read page by page: the rule first, then each example, non-example and
  edge case on a page of its own, with the handbook's diagrams, lists and tables.
- A lesson that is only read is learnt once its last page is read, and its record says
  how many times it was read. The naked single keeps its practice on a board after the
  reading, and its record keeps counting mistakes (S18, S19).
- What was learnt before the handbook arrived is kept.

---

## S21 — Be stopped from noting an impossible digit  ·  S

> As a player, I want the game to refuse a note the rules already exclude, and to show
> me why, so that my notes stay trustworthy and I see what I had missed.

**Acceptance criteria**
- A digit can't be added as a note in a cell when it already stands in that cell's row,
  column or box, as a given or as one of the player's digits. The note is refused and
  the cell's notes stay as they were.
- The player is shown every cell that holds the digit in the cell's row, column or
  box: those are the cells that rule the note out.
- Only the rules are checked, never the solution: a digit that is wrong for the cell
  but stands nowhere in its row, column or box can still be noted.
- Removing a note is never refused.
- Notes taken before a digit ruled them out are kept: placing a digit never changes
  the notes of other cells.
- A refused note makes no sound (S12).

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
- **S8:** notes are hidden, not deleted, under a placed digit.
- **S10:** conflicts flag every cell involved, givens included.
- **S11:** puzzles needing guesswork are never offered, at any level.
- **S11:** levels also keep a floor of givens (Easy 36, Medium 28), so an Easy board
  is quick to read; the techniques alone left Easy puzzles with about 24.
- **S12:** sounds belong to the front end, like the focus. The app plays them; the game
  layer knows nothing about them, and the CLI stays silent. So the acceptance test has
  no step for this story.
- **S13:** a revealed digit isn't told apart from the player's own afterwards.
- **S13:** hints fill empty cells before correcting wrong digits, so asking for one
  doesn't give away a mistake while there is still something to fill.
- **S14:** the pace of the reveal belongs to the front end. The app shows one digit
  after the other; the CLI reveals them all at once.
- **S15:** the game has no clock: front ends tell it how much time went by. The app
  counts whole seconds while it is on screen; the CLI counts the time taken to type
  each line.
- **S16, S17:** the welcome and the "about" belong to the app. The CLI still goes
  straight to the game, and its usage text plays the part of the welcome. The game
  layer is unchanged, so the acceptance test has no step for these stories.
- **S18:** a lesson's words and the judging of answers live in the game layer
  (`Lesson`, `Exercise`, `LessonSession`), so they are tested and every front end
  teaches the same thing. The engine explains a step (`NakedSingle`); front ends only
  show the current step and pass on answers.
- **S18:** an exercise board is drawn from a valid solution but needn't have a single
  solution: it is a position to look at, not a puzzle to finish.
- **S18:** progress inside a lesson isn't kept between sessions. (Finishing one is
  recorded since S19.)
- **S19:** what was learnt goes through the same storage port as the saved game, in a
  store of its own. Records are filed under the lesson's `id`, which never changes.
- **S20:** the lessons are data. `Content/handbook.md` is the source; a script cuts it
  into chapters, lessons and pages and writes the `Handbook.json` shipped with the game
  layer. A new page starts at each paragraph that opens with a bold label.
- **S20:** only the naked single has exercises so far. The other techniques are read:
  their examples are the handbook's candidate lists, not boards.
- **S20:** a lesson's `id` comes from its title (without what is in parentheses), with
  the chapter's in front when two lessons share a title. Renaming a section in the
  handbook therefore forgets that lesson's record.
- **S21:** the cells are pointed out for a moment only, by the front end; the game just
  names them when it refuses the note. Typing several notes at once in the terminal is
  all or nothing.
