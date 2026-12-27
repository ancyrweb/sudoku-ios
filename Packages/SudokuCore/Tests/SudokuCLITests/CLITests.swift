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

struct SessionTests {
  let empty = Position(row: 0, column: 2)!  // empty in the sample
  let given = Position(row: 0, column: 0)!  // a 5 in the sample
  let four = Digit(4)!

  @Test func placesInTheNamedCellAndFocusesIt() {
    var session = Session(game: .sample)

    let message = session.handle(.place(four, at: empty))

    #expect(message == nil)
    #expect(session.game.cell(at: empty) == .entry(four))
    #expect(session.focus == empty)
  }

  @Test func placesInTheFocusedCell() {
    var session = Session(game: .sample)
    _ = session.handle(.focus(empty))

    _ = session.handle(.place(four, at: nil))
    #expect(session.game.cell(at: empty) == .entry(four))

    _ = session.handle(.clear(at: nil))
    #expect(session.game.cell(at: empty) == .empty)
  }

  @Test func asksForACellWhenNothingIsFocused() {
    var session = Session(game: .sample)

    let message = session.handle(.place(four, at: nil))

    #expect(message?.contains("Pick a cell") == true)
    #expect(session.game == .sample)
  }

  @Test func explainsWhyAGivenCantChange() {
    var session = Session(game: .sample)

    let message = session.handle(.clear(at: given))

    #expect(message == "r1c1 is part of the puzzle and can't be changed.")
    #expect(session.game == .sample)
  }

  @Test func saysTheGameIsOverOnceSolved() throws {
    let solution = try #require(
      Grid(
        "534678912672195348198342567859761423426853791713924856961537284287419635345286179"))
    var session = Session(game: .sample)

    for position in Position.all where Game.sample.puzzle[position] == nil {
      #expect(session.handle(.place(solution[position]!, at: position)) == nil)
    }

    #expect(session.game.isSolved)
    #expect(session.handle(.clear(at: empty)) == "The puzzle is solved: the game is over.")
  }

  @Test func helpAndQuitLeaveTheGameAlone() {
    var session = Session(game: .sample)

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
    let firstRow = text.split(separator: "\n")[2]

    #expect(firstRow == "  1 | 5  3 [4]| ·  7  · | ·  ·  · |")
  }

  @Test func marksTheFocusedRowColumnAndCell() throws {
    let focus = try #require(Position(row: 0, column: 1))

    let lines = BoardText.render(.sample, focus: focus).split(separator: "\n")

    #expect(lines[0].contains("v2"))
    #expect(lines[2] == " >1 | 5 >3< · | ·  7  · | ·  ·  · |")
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
  @Test func playsByDefaultOrWithASeed() {
    #expect(Launch(arguments: []) == .play(seed: nil))
    #expect(Launch(arguments: ["--seed", "42"]) == .play(seed: 42))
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
  }
}

struct BenchTests {
  @Test func reportsOneLinePerTarget() {
    var rng = SeededGenerator(seed: 5)

    let lines = Bench.run(count: 2, using: &rng).split(separator: "\n")

    #expect(lines.count == 1 + Bench.targets.count)
    #expect(lines[1].hasPrefix("    40        2"))
    #expect(lines[1].hasSuffix("40/40.0/40"))
  }
}
