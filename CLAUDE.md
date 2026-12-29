# Sudoku

Personal toy project: a Sudoku game for iPad (MVP), later iPhone and Mac. The player
sees it as **Neuf** (the name under the icon); the project and the code keep `Sudoku`.
Product scope in `SCOPE.md`, MVP stories in `STORIES.md`.

## Architecture

- `Packages/SudokuCore`: local Swift package, all logic, no UI.
  - `SudokuEngine`: pure domain (Digit, Position, Grid, rules, solver, generator).
    No I/O, deterministic (inject randomness).
  - `SudokuGame`: the game session (`Game`): commands, queries, state. Depends only
    on `SudokuEngine`. Also the lessons (`Learning/`: `Lesson`, `Exercise`,
    `LessonSession`): their words and the judging of answers, and what the player has
    learnt (`LearningProgress`, kept by `SavedLearning`). Ports (protocols) for anything external, like persistence
    (`GameStore`), with the rules around them (`SavedGames`).
  - `SudokuStorage`: adapters for those ports (`FileGameStore`). The only code that
    touches the disk.
- `Sudoku/`: the iPad app (SwiftUI), a thin front end. It translates input into `Game`
  commands and renders state. No game rules here.
- `SudokuCLI` (in the package, product `sudoku`): terminal front end. Parsing
  (`Command`) and session state (`Session`) are tested; `main.swift` is only I/O.
  It must stay possible to play the whole game without the app.
  - `Sudoku/Design/Theme.swift` is the design system: colours, fonts, spacing, sizes
    and timings, as named tokens (`Theme.Palette.danger`, `Theme.Space.lg`). Views
    never write a literal colour, font or spacing: add or change a token there.
- Dependencies point down only: front ends → `SudokuGame` → `SudokuEngine`.
- UI state (like the focused cell) belongs to the front end. Game commands take
  explicit positions.

## Lessons

The lessons are data: `Content/handbook.md` is the source, and
`Tools/handbook_to_lessons.py` turns it into
`Packages/SudokuCore/Sources/SudokuGame/Learning/Handbook.json`, which the game layer
loads (`Handbook`, `Lesson`). Never edit the JSON by hand: change the handbook or the
script, run the script, and commit both. A lesson's `id` comes from its section title, and
the player's progress is filed under it.

## Stories

`STORIES.md` describes player behaviour and game rules, never interface details
(no buttons, colours, overlays, files). Technical notes go in its
"How the stories are built" section.

## Commands

Run from the repo root.

```sh
# Format, then lint (lint must be clean before committing)
swift format --in-place --recursive --parallel Packages Sudoku
swift format lint --strict --recursive --parallel Packages Sudoku

# Engine and game tests (on the Mac, no simulator), with warnings as errors
(cd Packages/SudokuCore && swift test -Xswiftc -warnings-as-errors)

# Play in the terminal: resumes the saved game; --level L / --seed N start a new one
(cd Packages/SudokuCore && swift run sudoku)

# List the lessons in the terminal, or follow one
(cd Packages/SudokuCore && swift run sudoku learn)
(cd Packages/SudokuCore && swift run sudoku learn naked-single)

# Rebuild the lessons after changing the handbook (Content/handbook.md)
python3 Tools/handbook_to_lessons.py

# Time the generator, in release like on the device
(cd Packages/SudokuCore && swift run -c release sudoku bench --count 100)

# Coverage of the package (llvm-cov show <same args> <file> for line detail).
# main.swift is excluded: it is only the CLI's I/O loop, with no logic to test.
# There is one test bundle per test target, so every one of them is passed.
(cd Packages/SudokuCore && swift test --enable-code-coverage \
  && BIN=$(swift build --show-bin-path) \
  && xcrun llvm-cov report \
    $(for t in "$BIN"/*.xctest; do echo "-object $t/Contents/MacOS/$(basename "$t" .xctest)"; done) \
    -instr-profile "$BIN/codecov/default.profdata" \
    -ignore-filename-regex='(\.build|Tests)/|SudokuCLI/main\.swift')

# Redraw the app icon (it is generated, not drawn by hand)
swift Tools/AppIcon.swift Sudoku/Assets.xcassets/AppIcon.appiconset/AppIcon.png

# Build the iPad app
xcodebuild -project Sudoku.xcodeproj -scheme Sudoku \
  -destination 'platform=iOS Simulator,name=iPad Pro 11-inch (M5)' build
```

Warnings as errors: on for the app (Xcode build settings). For the package it is
passed on the command line, because Xcode builds package dependencies with
`-suppress-warnings`, which conflicts with setting it in `Package.swift`.

`SudokuEngine` is compiled with `-O` even in debug (`Package.swift`): grading puzzles is
about 30 times slower without, enough to make a Hard puzzle take seconds.

## Code style

- `swift-format` with `.swift-format` at the root: 2-space indentation, 100 columns.
  `.editorconfig` mirrors it for Xcode.
- Every public declaration has a doc comment, starting with a one-line summary.
- Protocol types are written `any P` (`ExistentialAny` is on).
- Negate booleans with `== false`, never a prefix `!`: `cell.isGiven == false`, not
  `!cell.isGiven`. (`!` stays fine for `!=` and force unwraps.)
- Use blank lines to separate logical steps inside a function. The formatter keeps
  blank lines but never adds them, so this is on us:
  - a blank line after a `guard` (or a group of guards) before the main work
  - a blank line between distinct steps (set up, compute, store, return)
  - tests: arrange / act / assert separated by blank lines
- Tests use Swift Testing (`import Testing`, `@Test`, `#expect`, `#require`).
- `AcceptanceTests` plays whole games through the public API only (no `@testable`),
  one step per story. Extend it with each story.

## Workflow

- One commit per story (or per hygiene change). Format, lint and test before committing.
- Commit without being asked, once a story or hygiene change is formatted, linted and
  tested. Never push unless asked.
