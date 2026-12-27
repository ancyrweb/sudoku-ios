// Acceptance tests: whole games played through the public API of the engine and the
// game layer, with no front end and no `@testable`. Each step names the story whose
// acceptance criteria it demonstrates (see STORIES.md).

import SudokuEngine
import SudokuGame
import Testing

@Suite("Playing a full game")
struct FullGameTests {
  /// The solution of `Game.sample`, as a player would work it out.
  let solution = Grid(
    """
    534678912
    672195348
    198342567
    859761423
    426853791
    713924856
    961537284
    287419635
    345286179
    """)!

  @Test("From the first look to the last digit, with a few mistakes on the way")
  func playsTheSampleToTheEnd() throws {
    // S1 — Read a puzzle: givens are told apart from empty cells.
    var game = Game.sample
    let givens = Position.all.filter { game.cell(at: $0).isGiven }
    let toFill = Position.all.filter { game.cell(at: $0) == .empty }

    #expect(givens.count == 30)
    #expect(toFill.count == 51)
    #expect(game.isSolved == false)

    // S2 — Focus on a cell: the player sees the 20 cells that constrain it.
    let r1c3 = try #require(Position(row: 0, column: 2))

    #expect(r1c3.peers.count == 20)
    #expect(r1c3.peers.compactMap { game.board[$0] }.contains(Digit(5)!))  // so no 5 here

    // S3 — Fill and clear: givens can't be touched; any digit goes in an empty cell,
    // even a wrong one, and can be changed or cleared.
    let r1c1 = try #require(Position(row: 0, column: 0))

    #expect(throws: MoveError.cellIsGiven) { try game.place(Digit(9)!, at: r1c1) }
    #expect(game.cell(at: r1c1) == .given(Digit(5)!))

    try game.place(Digit(5)!, at: r1c3)  // breaks the rules: row 1 already has a 5
    #expect(game.cell(at: r1c3) == .entry(Digit(5)!))

    try game.place(Digit(2)!, at: r1c3)  // a second thought, still wrong
    try game.clear(at: r1c3)  // start over on this cell
    #expect(game.cell(at: r1c3) == .empty)

    // S4 — Finish: fill every cell, with one mistake left in the last one.
    let last = try #require(toFill.last)
    let wrong = try #require(Digit.all.first { $0 != solution[last] })

    for position in toFill where position != last {
      try game.place(solution[position]!, at: position)
    }

    try game.place(wrong, at: last)

    #expect(game.board.filledCount == 81)
    #expect(game.isSolved == false)  // full, but not solved, and no hint where

    // Fixing the mistake solves the puzzle the moment the digit goes in...
    try game.place(solution[last]!, at: last)

    #expect(game.isSolved)
    #expect(game.board == solution)

    // ...and the game is over: nothing can change any more.
    let finished = game

    #expect(throws: MoveError.gameIsOver) { try game.clear(at: last) }
    #expect(throws: MoveError.gameIsOver) { try game.place(Digit(1)!, at: r1c3) }
    #expect(game == finished)
  }
}
