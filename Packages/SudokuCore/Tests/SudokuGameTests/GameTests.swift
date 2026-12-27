import SudokuEngine
import Testing

@testable import SudokuGame

struct GameTests {
  @Test func puzzleDigitsAreGivens() throws {
    let game = Game.sample
    let topLeft = try #require(Position(row: 0, column: 0))

    #expect(game.cell(at: topLeft) == .given(try #require(Digit(5))))
    #expect(game.cell(at: topLeft).isGiven)
  }

  @Test func otherCellsStartEmpty() throws {
    let game = Game.sample
    let position = try #require(Position(row: 0, column: 2))

    #expect(game.cell(at: position) == .empty)
    #expect(game.cell(at: position).digit == nil)
  }

  @Test func sampleHasThirtyGivens() {
    let givens = Position.all.filter { Game.sample.cell(at: $0).isGiven }

    #expect(givens.count == 30)
  }
}

struct MoveTests {
  let empty = Position(row: 0, column: 2)!  // empty in the sample
  let given = Position(row: 0, column: 0)!  // a 5 in the sample
  let three = Digit(3)!
  let four = Digit(4)!

  @Test func placesADigitInAnEmptyCell() throws {
    var game = Game.sample

    try game.place(four, at: empty)

    #expect(game.cell(at: empty) == .entry(four))
    #expect(game.cell(at: empty).digit == four)
    #expect(game.cell(at: empty).isGiven == false)
  }

  @Test func placingAgainReplacesTheDigit() throws {
    var game = Game.sample
    try game.place(four, at: empty)

    try game.place(three, at: empty)

    #expect(game.cell(at: empty) == .entry(three))
  }

  @Test func acceptsDigitsThatBreakTheRules() throws {
    var game = Game.sample

    // Row 1 already has a 5 (the given at r1c1).
    try game.place(Digit(5)!, at: empty)

    #expect(game.cell(at: empty) == .entry(Digit(5)!))
  }

  @Test func clearsAPlacedDigit() throws {
    var game = Game.sample
    try game.place(four, at: empty)

    try game.clear(at: empty)

    #expect(game.cell(at: empty) == .empty)
    #expect(game == Game.sample)
  }

  @Test func clearingAnEmptyCellDoesNothing() throws {
    var game = Game.sample

    try game.clear(at: empty)

    #expect(game == Game.sample)
  }

  @Test func refusesToChangeAGiven() {
    var game = Game.sample

    #expect(throws: MoveError.cellIsGiven) { try game.place(four, at: given) }
    #expect(throws: MoveError.cellIsGiven) { try game.clear(at: given) }

    #expect(game == Game.sample)
  }
}
