import SudokuEngine
import SudokuGame
import Testing

@testable import SudokuCLI

struct CommandTests {
  let r3c5 = Position(row: 2, column: 4)!
  let seven = Digit(7)!

  @Test func parsesCellNotation() {
    #expect(Position(playerNotation: "r3c5") == r3c5)
    #expect(Position(playerNotation: "R3C5") == r3c5)
    #expect(Position(playerNotation: "r0c5") == nil)
    #expect(Position(playerNotation: "r3c10") == nil)
    #expect(Position(playerNotation: "c3r5") == nil)
    #expect(Position(playerNotation: "r3") == nil)
  }

  @Test func parsesFocusPlaceAndClear() {
    #expect(Command(parsing: "r3c5") == .focus(r3c5))
    #expect(Command(parsing: "r3c5 7") == .place(seven, at: r3c5))
    #expect(Command(parsing: "  7 ") == .place(seven, at: nil))
    #expect(Command(parsing: "r3c5 x") == .clear(at: r3c5))
    #expect(Command(parsing: "r3c5 .") == .clear(at: r3c5))
    #expect(Command(parsing: "0") == .clear(at: nil))
  }

  @Test func parsesKeywords() {
    #expect(Command(parsing: "help") == .help)
    #expect(Command(parsing: "?") == .help)
    #expect(Command(parsing: "Quit") == .quit)
    #expect(Command(parsing: "exit") == .quit)
  }

  @Test func rejectsAnythingElse() {
    #expect(Command(parsing: "") == nil)
    #expect(Command(parsing: "r3c5 10") == nil)
    #expect(Command(parsing: "hello") == nil)
    #expect(Command(parsing: "7 r3c5") == nil)
    #expect(Command(parsing: "r3c5 7 8") == nil)
  }
}

extension Session {
  /// A session on the sample, whose new games come from a seeded generator.
  static func sample(seed: UInt64 = 1) -> Session {
    var rng = SeededGenerator(seed: seed)

    return Session(game: .sample, rng: SeededGenerator(seed: seed)) {
      .generate($0, using: &rng)
    }
  }
}

struct SessionTests {
  let empty = Position(row: 0, column: 2)!  // empty in the sample
  let given = Position(row: 0, column: 0)!  // a 5 in the sample
  let four = Digit(4)!

  @Test func placesInTheNamedCellAndFocusesIt() {
    var session = Session.sample()

    let message = session.handle(.place(four, at: empty))

    #expect(message == nil)
    #expect(session.game.cell(at: empty) == .entry(four))
    #expect(session.focus == empty)
  }

  @Test func placesInTheFocusedCell() {
    var session = Session.sample()
    _ = session.handle(.focus(empty))

    _ = session.handle(.place(four, at: nil))
    #expect(session.game.cell(at: empty) == .entry(four))

    _ = session.handle(.clear(at: nil))
    #expect(session.game.cell(at: empty) == .empty)
  }

  @Test func asksForACellWhenNothingIsFocused() {
    var session = Session.sample()

    let message = session.handle(.place(four, at: nil))

    #expect(message?.contains("Pick a cell") == true)
    #expect(session.game == .sample)
  }

  @Test func explainsWhyAGivenCantChange() {
    var session = Session.sample()

    let message = session.handle(.clear(at: given))

    #expect(message == "r1c1 is part of the puzzle and can't be changed.")
    #expect(session.game == .sample)
  }

  @Test func saysTheGameIsOverOnceSolved() throws {
    let solution = try #require(
      Grid(
        "534678912672195348198342567859761423426853791713924856961537284287419635345286179"))
    var session = Session.sample()

    for position in Position.all where Game.sample.puzzle[position] == nil {
      #expect(session.handle(.place(solution[position]!, at: position)) == nil)
    }

    #expect(session.game.isSolved)
    #expect(session.handle(.clear(at: empty))?.hasPrefix("The puzzle is solved") == true)
  }

  @Test func helpAndQuitLeaveTheGameAlone() {
    var session = Session.sample()

    #expect(session.handle(.help) == Session.help)
    #expect(session.handle(.quit) == nil)

    #expect(session.game == .sample)
    #expect(session.focus == nil)
  }
}

struct BoardTextTests {
  @Test func showsGivensEntriesAndEmptyCellsDifferently() throws {
    var game = Game.sample
    try game.place(Digit(4)!, at: Position(row: 0, column: 2)!)

    let text = BoardText.render(game, focus: nil)
    let firstRow = text.split(separator: "\n")[3]

    #expect(firstRow == "  1 | 5  3 [4]| ·  7  · | ·  ·  · |")
  }

  @Test func marksTheFocusedRowColumnAndCell() throws {
    let focus = try #require(Position(row: 0, column: 1))

    let lines = BoardText.render(.sample, focus: focus).split(separator: "\n")

    #expect(lines[1].contains("v2"))
    #expect(lines[3] == " >1 | 5 >3< · | ·  7  · | ·  ·  · |")
  }

  @Test func describesTheFocusedCell() throws {
    var game = Game.sample
    let empty = try #require(Position(row: 0, column: 2))
    let given = try #require(Position(row: 0, column: 0))

    #expect(BoardText.status(game, focus: nil) == nil)
    #expect(BoardText.status(game, focus: empty) == "r1c3: empty")
    #expect(BoardText.status(game, focus: given) == "r1c1: 5, part of the puzzle")

    try game.place(Digit(4)!, at: empty)
    #expect(BoardText.status(game, focus: empty) == "r1c3: 4, yours")
  }
}

struct LaunchTests {
  @Test func resumesByDefaultAndStartsNewWithOptions() {
    #expect(Launch(arguments: []) == .resume)
    #expect(Launch(arguments: ["--seed", "42"]) == .play(.easy, seed: 42))
    #expect(Launch(arguments: ["--level", "hard"]) == .play(.hard, seed: nil))
    #expect(Launch(arguments: ["--seed", "7", "--level", "medium"]) == .play(.medium, seed: 7))
  }

  @Test func benchesWithAnOptionalCount() {
    #expect(Launch(arguments: ["bench"]) == .bench(count: 20))
    #expect(Launch(arguments: ["bench", "--count", "5"]) == .bench(count: 5))
  }

  @Test func rejectsAnythingElse() {
    #expect(Launch(arguments: ["--seed"]) == nil)
    #expect(Launch(arguments: ["--seed", "-1"]) == nil)
    #expect(Launch(arguments: ["bench", "--count", "0"]) == nil)
    #expect(Launch(arguments: ["bench", "5"]) == nil)
    #expect(Launch(arguments: ["play"]) == nil)
    #expect(Launch(arguments: ["--level", "expert"]) == nil)
    #expect(Launch(arguments: ["--level", "easy", "--level", "hard"]) == nil)
  }
}

extension LaunchTests {
  @Test func usageMentionsEveryOption() {
    for option in ["--level", "--seed", "bench", "--count"] {
      #expect(Launch.usage.contains(option))
    }
  }
}

struct BenchTests {
  @Test func reportsOneLinePerLevel() {
    var rng = SeededGenerator(seed: 5)

    let lines = Bench.run(count: 2, using: &rng).split(separator: "\n")

    #expect(lines.count == 1 + Difficulty.allCases.count)
    #expect(lines[1].hasPrefix("Easy          2"))
    #expect(lines[1].hasSuffix("36/36.0/36"))
    #expect(lines[3].hasPrefix("Hard          2"))
  }
}

struct NewGameCommandTests {
  let empty = Position(row: 0, column: 2)!

  @Test func parsesNewGameAndAnswers() {
    #expect(Command(parsing: "new") == .newGame(nil))
    #expect(Command(parsing: "new Hard") == .newGame(.hard))
    #expect(Command(parsing: "new expert") == nil)
    #expect(Command(parsing: "yes") == .confirm(true))
    #expect(Command(parsing: "n") == .confirm(false))
  }

  @Test func startsRightAwayWhenNothingWouldBeLost() {
    var session = Session.sample()
    _ = session.handle(.focus(empty))

    let message = session.handle(.newGame(.hard))

    #expect(message == "New Hard game.")
    #expect(session.game.difficulty == .hard)
    #expect(session.game.puzzle != Game.sample.puzzle)
    #expect(session.focus == nil)
  }

  @Test func newWithoutALevelKeepsTheCurrentOne() {
    var session = Session.sample()

    _ = session.handle(.newGame(nil))

    #expect(session.game.difficulty == Game.sample.difficulty)
    #expect(session.game.puzzle != Game.sample.puzzle)
  }

  @Test func asksBeforeLosingProgressAndStartsOnYes() {
    var session = Session.sample()
    _ = session.handle(.place(Digit(4)!, at: empty))
    let inProgress = session.game

    let question = session.handle(.newGame(.easy))

    #expect(question == "Your current puzzle will be lost. Start a new Easy game? (yes/no)")
    #expect(session.game == inProgress)

    #expect(session.handle(.confirm(true)) == "New Easy game.")
    #expect(session.game.difficulty == .easy)
  }

  @Test func noKeepsTheCurrentGame() {
    var session = Session.sample()
    _ = session.handle(.place(Digit(4)!, at: empty))
    let inProgress = session.game
    _ = session.handle(.newGame(.easy))

    let message = session.handle(.confirm(false))

    #expect(message == "Keeping the current game.")
    #expect(session.game == inProgress)
    #expect(session.pending == nil)
  }

  @Test func anyOtherCommandBacksOut() {
    var session = Session.sample()
    _ = session.handle(.place(Digit(4)!, at: empty))
    _ = session.handle(.newGame(.easy))

    _ = session.handle(.focus(empty))

    #expect(session.pending == nil)
    #expect(session.handle(.confirm(true)) == "There is nothing to confirm.")
    #expect(session.game.difficulty == Game.sample.difficulty)
  }

  @Test func boardShowsTheLevel() {
    let firstLine = BoardText.render(.sample, focus: nil).split(separator: "\n")[0]

    #expect(firstLine == "    Medium · 0:00")
  }
}

struct NotesCommandTests {
  let empty = Position(row: 0, column: 2)!
  let given = Position(row: 0, column: 0)!

  @Test func parsesNoteToggles() {
    #expect(Command(parsing: "r1c3 n4") == .toggleNotes([Digit(4)!], at: empty))
    #expect(Command(parsing: "n125") == .toggleNotes([Digit(1)!, Digit(2)!, Digit(5)!], at: nil))
    #expect(Command(parsing: "notes") == .showNotes)
    #expect(Command(parsing: "n4x") == nil)
    #expect(Command(parsing: "n0") == nil)
  }

  @Test func togglesNotesAndShowsThemInTheStatus() {
    var session = Session.sample()

    #expect(session.handle(.toggleNotes([Digit(1)!, Digit(2)!], at: empty)) == nil)

    #expect(session.game.notes(at: empty) == [Digit(1)!, Digit(2)!])
    #expect(BoardText.status(session.game, focus: empty) == "r1c3: empty, notes 1 2")
  }

  @Test func marksCellsWithNotesOnTheBoard() {
    var session = Session.sample()
    _ = session.handle(.toggleNotes([Digit(1)!], at: empty))

    let firstRow = BoardText.render(session.game, focus: nil).split(separator: "\n")[3]

    #expect(firstRow == "  1 | 5  3  ∴ | ·  7  · | ·  ·  · |")
  }

  @Test func explainsRefusedNotes() {
    var session = Session.sample()
    _ = session.handle(.place(Digit(4)!, at: empty))

    #expect(session.handle(.toggleNotes([Digit(1)!], at: empty))?.contains("holds a digit") == true)
    #expect(
      session.handle(.toggleNotes([Digit(1)!], at: given))?.contains("part of the puzzle") == true)
  }

  @Test func explainsANoteTheRulesExclude() {
    var session = Session.sample()
    let r2c2 = Position(row: 1, column: 1)!

    #expect(
      session.handle(.toggleNotes([Digit(5)!], at: empty))
        == "5 can't be noted in r1c3: it is already in r1c1.")
    #expect(
      session.handle(.toggleNotes([Digit(9)!], at: r2c2))
        == "9 can't be noted in r2c2: it is already in r2c5, r3c2.")
    #expect(session.game == Game.sample)
  }

  @Test func severalNotesAtOnceAreAllOrNothing() {
    var session = Session.sample()

    let answer = session.handle(.toggleNotes([Digit(1)!, Digit(5)!, Digit(2)!], at: empty))

    #expect(answer == "5 can't be noted in r1c3: it is already in r1c1.")
    #expect(session.game.notes(at: empty).isEmpty)
  }

  @Test func drawsEveryNoteInItsOwnSpot() throws {
    var game = Game.sample
    try game.toggleNote(Digit(1)!, at: empty)
    try game.toggleNote(Digit(2)!, at: empty)
    try game.toggleNote(Digit(4)!, at: empty)
    try game.place(Digit(6)!, at: Position(row: 0, column: 3)!)
    try game.toggleNote(Digit(8)!, at: Position(row: 0, column: 8)!)

    let lines = BoardText.renderNotes(game).split(separator: "\n").map(String.init)

    #expect(lines[0] == "+-----------+-----------+-----------+")
    #expect(lines[1] == "|        12.|        ...|... ... ...|")
    #expect(lines[2] == "| 5   3  4..|[6]  7  ...|... ... ...|")
    #expect(lines[3] == "|        ...|        ...|... ... .8.|")
    #expect(Set(lines.map(\.count)) == [37])
  }

  @Test func showNotesReturnsTheNotesBoard() {
    var session = Session.sample()

    #expect(session.handle(.showNotes) == BoardText.renderNotes(.sample))
  }
}

struct SameDigitTests {
  @Test func marksOtherCellsHoldingTheFocusedDigit() throws {
    var game = Game.sample
    let r1c1 = try #require(Position(row: 0, column: 0))  // a given 5
    try game.place(Digit(5)!, at: try #require(Position(row: 2, column: 6)))  // r3c7

    let lines = BoardText.render(game, focus: r1c1).split(separator: "\n").map(String.init)

    #expect(lines[3] == " >1 |>5< 3  · | ·  7  · | ·  ·  · |")
    #expect(lines[4] == "  2 | 6  ·  · | 1  9 *5*| ·  ·  · |")  // the given at r2c6
    #expect(lines[5] == "  3 | ·  9  8 | ·  ·  · |{5} 6  · |")  // the player's at r3c7
  }

  @Test func marksTheFocusedDigitInNotes() throws {
    var game = Game.sample
    let r3c7 = try #require(Position(row: 2, column: 6))
    try game.toggleNote(Digit(5)!, at: r3c7)
    try game.toggleNote(Digit(4)!, at: r3c7)
    let r1c1 = try #require(Position(row: 0, column: 0))

    let lines = BoardText.renderNotes(game, focus: r1c1).split(separator: "\n")

    #expect(lines.first { $0.contains("*") } == "|...  9   8 |... ... ...|4*.  6  ...|")
  }

  @Test func showNotesUsesTheFocus() {
    var session = Session.sample()
    let r1c1 = Position(row: 0, column: 0)!
    _ = session.handle(.focus(r1c1))

    #expect(session.handle(.showNotes) == BoardText.renderNotes(.sample, focus: r1c1))
  }
}

struct ConflictMarkTests {
  @Test func marksEveryCellInConflict() throws {
    var game = Game.sample
    let r1c3 = try #require(Position(row: 0, column: 2))
    try game.place(Digit(5)!, at: r1c3)

    let firstRow = BoardText.render(game, focus: nil).split(separator: "\n")[3]

    #expect(firstRow == "  1 |!5! 3 !5!| ·  7  · | ·  ·  · |")
  }

  @Test func theStatusTellsOfTheConflict() throws {
    var game = Game.sample
    let r1c1 = try #require(Position(row: 0, column: 0))
    let r1c3 = try #require(Position(row: 0, column: 2))
    try game.place(Digit(5)!, at: r1c3)

    #expect(
      BoardText.status(game, focus: r1c1)
        == "r1c1: 5, part of the puzzle, repeated in its row, column or box")
    #expect(
      BoardText.status(game, focus: r1c3) == "r1c3: 5, yours, repeated in its row, column or box")
  }
}

struct HintCommandTests {
  @Test func parsesHint() {
    #expect(Command(parsing: "hint") == .hint)
    #expect(Command(parsing: "Hint") == .hint)
  }

  @Test func revealsADigitAndFocusesItsCell() throws {
    var session = Session.sample()

    let message = session.handle(.hint)
    let position = try #require(session.focus)

    #expect(Game.sample.cell(at: position) == .empty)
    #expect(session.game.board.filledCount == Game.sample.board.filledCount + 1)
    #expect(message == "Hint: \(position) is \(session.game.board[position]!).")
  }

  @Test func saysWhyThereIsNoHint() throws {
    let puzzle = try #require(Grid("55" + String(repeating: ".", count: 79)))
    var session = Session(
      game: Game(puzzle: puzzle, difficulty: .easy), rng: SeededGenerator(seed: 1)
    ) { _ in .sample }

    #expect(session.handle(.hint)?.hasPrefix("This puzzle has no solution") == true)
    #expect(session.focus == nil)
  }

  @Test func helpMentionsHints() {
    #expect(Session.help.contains("hint"))
  }
}

struct SolveCommandTests {
  let empty = Position(row: 0, column: 2)!  // empty in the sample

  @Test func parsesSolve() {
    #expect(Command(parsing: "solve") == .solve)
  }

  @Test func asksEvenWhenTheGameIsUntouched() {
    var session = Session.sample()
    _ = session.handle(.focus(empty))

    let question = session.handle(.solve)

    #expect(question == "The game will finish the puzzle for you. Reveal the solution? (yes/no)")
    #expect(session.game == .sample)

    #expect(session.handle(.confirm(true)) == "Revealed the last 51 digits.")
    #expect(session.game.isSolved)
    #expect(session.focus == nil)
  }

  @Test func asksBeforeFinishingAGameInProgress() {
    var session = Session.sample()
    _ = session.handle(.place(Digit(1)!, at: empty))  // wrong: the solution has 4 here
    let inProgress = session.game

    let question = session.handle(.solve)

    #expect(question == "The game will finish the puzzle for you. Reveal the solution? (yes/no)")
    #expect(session.pending == .solve)
    #expect(session.game == inProgress)

    #expect(session.handle(.confirm(true)) == "Revealed the last 51 digits.")  // 50 + the fix
    #expect(session.game.isSolved)
  }

  @Test func noKeepsPlaying() {
    var session = Session.sample()
    _ = session.handle(.place(Digit(4)!, at: empty))
    let inProgress = session.game
    _ = session.handle(.solve)

    #expect(session.handle(.confirm(false)) == "Keeping the current game.")
    #expect(session.game == inProgress)
  }

  @Test func aSolvedGameHasNothingLeftToReveal() {
    var session = Session.sample()
    _ = session.handle(.solve)
    _ = session.handle(.confirm(true))

    #expect(session.handle(.solve)?.hasPrefix("The puzzle is solved") == true)
    #expect(session.pending == nil)
  }

  @Test func aPuzzleWithoutSolutionCantBeSolved() throws {
    let puzzle = try #require(Grid("55" + String(repeating: ".", count: 79)))
    var session = Session(
      game: Game(puzzle: puzzle, difficulty: .easy), rng: SeededGenerator(seed: 1)
    ) { _ in .sample }
    _ = session.handle(.solve)

    #expect(session.handle(.confirm(true))?.hasPrefix("This puzzle has no solution") == true)
  }

  @Test func helpMentionsSolve() {
    #expect(Session.help.contains("solve"))
  }
}

struct ClockTests {
  @Test func showsMinutesAndSeconds() {
    #expect(BoardText.clock(.zero) == "0:00")
    #expect(BoardText.clock(.seconds(65)) == "1:05")
    #expect(BoardText.clock(.milliseconds(59_999)) == "0:59")
    #expect(BoardText.clock(.seconds(754)) == "12:34")
  }

  @Test func showsHoursFromOneHourOn() {
    #expect(BoardText.clock(.seconds(3600)) == "1:00:00")
    #expect(BoardText.clock(.seconds(4025)) == "1:07:05")
  }

  @Test func theBoardShowsTheTimeSpent() {
    var session = Session.sample()

    session.spend(.seconds(125))
    let firstLine = BoardText.render(session.game, focus: nil).split(separator: "\n")[0]

    #expect(firstLine == "    Medium · 2:05")
  }
}

struct LearnLaunchTests {
  @Test func listsTheLessonsOrFollowsOne() {
    #expect(Launch(arguments: ["learn"]) == .learn(lesson: nil, seed: nil))
    #expect(Launch(arguments: ["learn", "x-wing"]) == .learn(lesson: "x-wing", seed: nil))
    #expect(
      Launch(arguments: ["learn", "naked-single", "--seed", "7"])
        == .learn(lesson: "naked-single", seed: 7))
  }

  @Test func rejectsAnythingElse() {
    #expect(Launch(arguments: ["learn", "--seed"]) == nil)
    #expect(Launch(arguments: ["learn", "--seed", "7"]) == nil)
    #expect(Launch(arguments: ["learn", "naked-single", "--seed", "x"]) == nil)
    #expect(Launch(arguments: ["learn", "naked-single", "--level", "easy"]) == nil)
    #expect(Launch(arguments: ["learn", "--level", "easy", "x"]) == nil)
    #expect(Launch.usage.contains("sudoku learn NAME"))
  }
}

struct ClassroomTests {
  /// A lesson with one page of every kind of block, then the naked single's practice.
  static let lesson = Lesson(
    id: "naked-single", title: "Naked Single", summary: "",
    pages: [
      Page(blocks: [
        .paragraph("**Rule:** place *it*."), .code("a b\n  c"),
        .list(["one", "**two**"], ordered: true), .list(["dot"], ordered: false),
        .table([["Start", "Count"], ["`Cells`", "Digits"]]),
      ])
    ], practice: .nakedSingle)

  /// A classroom on the seeded lesson, with one exercise to practise on.
  static func classroom(seed: UInt64 = 5) -> Classroom {
    var rng = SeededGenerator(seed: seed)

    return Classroom(
      lesson: lesson.start(practice: 1, using: &rng), progress: LearningProgress())
  }

  /// The classroom moved to its first exercise, which points at a cell.
  static func atTheGuidedExercise() throws -> (Classroom, NakedSingle) {
    var classroom = classroom()
    _ = classroom.handle("")
    _ = classroom.handle("next")

    guard case .exercise(let exercise) = classroom.lesson.current else {
      throw LessonError.nothingToAnswer
    }

    return (classroom, try #require(exercise.solutions.first))
  }

  @Test func showsTheExplanationFirst() {
    let classroom = Self.classroom()

    #expect(
      classroom.screen == """
        Naked Single · step 1 of 4

        Rule: place it.

            a b
              c

          1. one
          2. two

          - dot

          Start | Count
          Cells | Digits

        Press Enter to go on.
        """)
    #expect(classroom.isOver == false)
  }

  @Test func anEmptyLineOrNextMovesOn() {
    var classroom = Self.classroom()

    #expect(classroom.handle("  ") == nil)
    #expect(classroom.screen.hasPrefix("Naked Single · step 2 of 4"))

    #expect(classroom.handle("Next") == nil)
    #expect(classroom.screen.hasPrefix("Naked Single · step 3 of 4"))
  }

  @Test func theExampleShowsItsBoardWithTheCellMarked() {
    var classroom = Self.classroom()
    _ = classroom.handle("")

    guard case .example(let example) = classroom.lesson.current else {
      Issue.record("The second step should be an example")
      return
    }

    #expect(classroom.screen.contains("+---------+---------+---------+"))
    #expect(classroom.screen.contains(">·<"))
    #expect(classroom.screen.contains(example.text))
    #expect(classroom.screen.contains("Easy") == false)  // a lesson has no level
  }

  @Test func readingStepsHaveNothingToAnswer() {
    var classroom = Self.classroom()

    #expect(classroom.handle("r1c1 5") == "There is nothing to answer here. Press Enter to go on.")
  }

  @Test func anExerciseWaitsForItsAnswer() throws {
    var (classroom, _) = try Self.atTheGuidedExercise()

    #expect(classroom.screen.contains("which one is left?"))
    #expect(classroom.handle("") == "Solve the exercise first: place a digit, like \"r3c5 7\".")
    #expect(classroom.screen.hasPrefix("Naked Single · step 3 of 4"))
  }

  @Test func aDigitAloneAnswersTheCellPointedAt() throws {
    var (classroom, single) = try Self.atTheGuidedExercise()
    let wrong = try #require(Digit.all.first { $0 != single.digit })

    #expect(classroom.handle("\(wrong)")?.hasSuffix("Count again.") == true)
    #expect(classroom.lesson.mistakes == 1)

    #expect(classroom.handle("\(single.digit)") == "Right! \(single.reasoning)")
    #expect(classroom.screen.contains(">\(single.digit)<"))
    #expect(classroom.screen.hasSuffix("Press Enter to go on."))
  }

  @Test func aSolvedExerciseTakesNoMoreAnswers() throws {
    var (classroom, single) = try Self.atTheGuidedExercise()
    _ = classroom.handle("\(single.position) \(single.digit)")

    #expect(
      classroom.handle("\(single.digit)")
        == "There is nothing to answer here. Press Enter to go on.")
  }

  @Test func aFreeExerciseNeedsTheCellNamed() throws {
    var (classroom, single) = try Self.atTheGuidedExercise()
    _ = classroom.handle("\(single.digit)")
    _ = classroom.handle("")

    guard case .exercise(let exercise) = classroom.lesson.current else {
      Issue.record("The last step should be an exercise")
      return
    }

    let found = try #require(exercise.solutions.first)

    #expect(classroom.screen.contains("Find a cell with a single candidate left"))
    #expect(classroom.handle("\(found.digit)") == "Name the cell too, like \"r3c5 7\".")
    #expect(classroom.handle("\(found.position) \(found.digit)")?.hasPrefix("Right!") == true)
  }

  @Test func endsWithTheScore() throws {
    var (classroom, single) = try Self.atTheGuidedExercise()
    let wrong = try #require(Digit.all.first { $0 != single.digit })
    _ = classroom.handle("\(wrong)")
    _ = classroom.handle("\(single.digit)")
    _ = classroom.handle("")

    guard case .exercise(let exercise) = classroom.lesson.current else {
      Issue.record("The last step should be an exercise")
      return
    }

    let found = try #require(exercise.solutions.first)
    _ = classroom.handle("\(found.position) \(found.digit)")
    _ = classroom.handle("")

    #expect(classroom.isOver)
    #expect(
      classroom.screen.hasPrefix("Lesson complete: Naked Single, with 1 mistake. Well done.\n"))
    #expect(classroom.screen.hasSuffix("Lessons learnt: 1 of \(Lesson.all.count)"))
    #expect(classroom.progress.hasLearnt(.nakedSingle))
    #expect(classroom.handle("") == "The lesson is complete.")
    #expect(classroom.handle("r1c1 5") == "The lesson is complete.")
  }

  @Test func countsMistakesInThePlural() throws {
    var (classroom, single) = try Self.atTheGuidedExercise()
    _ = classroom.handle("\(single.digit)")
    _ = classroom.handle("")

    guard case .exercise(let exercise) = classroom.lesson.current else {
      Issue.record("The last step should be an exercise")
      return
    }

    let found = try #require(exercise.solutions.first)
    _ = classroom.handle("\(found.position) \(found.digit)")
    _ = classroom.handle("")

    #expect(
      classroom.screen.hasPrefix("Lesson complete: Naked Single, with 0 mistakes. Well done.\n"))
  }

  @Test func listsTheLessonsAndWhatWasLearnt() throws {
    let (classroom, _) = try Self.atTheGuidedExercise()

    #expect(classroom.progress == LearningProgress())  // nothing is recorded on the way

    let before = Classroom.catalog(classroom.progress)

    #expect(before.hasPrefix("Lessons learnt: 0 of \(Lesson.all.count)\n\n"))
    #expect(before.contains("\nSingles\n  [ ] naked-single: Naked single"))
    #expect(before.contains("[ ] x-wing: X-Wing (size 2). Not learnt yet."))
    #expect(before.contains("[x]") == false)
    #expect(before.hasSuffix("like \"sudoku learn naked-single\"."))
  }

  @Test func marksTheLessonsLearntInTheList() throws {
    var (classroom, single) = try Self.atTheGuidedExercise()
    _ = classroom.handle("\(single.digit)")
    _ = classroom.handle("")

    guard case .exercise(let exercise) = classroom.lesson.current else {
      Issue.record("The last step should be an exercise")
      return
    }

    let found = try #require(exercise.solutions.first)
    _ = classroom.handle("\(found.position) \(found.digit)")
    _ = classroom.handle("")

    let after = Classroom.catalog(classroom.progress)

    #expect(after.hasPrefix("Lessons learnt: 1 of \(Lesson.all.count)\n"))
    #expect(after.contains("[x] naked-single: Naked single"))
    #expect(after.contains("Completed once, with no mistakes."))
  }

  @Test func aLessonThatIsOnlyReadEndsWithoutAScore() {
    let reading = Lesson(
      id: "x-wing", title: "X-Wing", summary: "",
      pages: [Page(blocks: [.paragraph("One.")]), Page(blocks: [.paragraph("Two.")])],
      practice: nil)
    var rng = SeededGenerator(seed: 1)
    var classroom = Classroom(lesson: reading.start(using: &rng), progress: LearningProgress())

    #expect(classroom.screen.hasPrefix("X-Wing · step 1 of 2\n\nOne."))
    #expect(classroom.handle("r1c1 5") == "There is nothing to answer here. Press Enter to go on.")

    _ = classroom.handle("")
    _ = classroom.handle("")

    #expect(classroom.isOver)
    #expect(classroom.screen.hasPrefix("Lesson complete: X-Wing. Well done.\n"))
    #expect(classroom.progress.status(of: reading) == "Read once")
  }

  @Test func helpsAndRejectsWhatItDoesntKnow() {
    var classroom = Self.classroom()

    #expect(classroom.handle("help") == Classroom.help)
    #expect(
      classroom.handle("r1c1") == "Didn't get that. Type \"help\" for what you can do in a lesson.")
    #expect(classroom.handle("hello")?.hasPrefix("Didn't get that.") == true)
    #expect(classroom.screen.hasPrefix("Naked Single · step 1 of 4"))
  }
}
