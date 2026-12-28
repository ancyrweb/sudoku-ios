import Testing

@testable import SudokuEngine

/// Cells by player notation, to keep the positions readable.
private func cell(_ name: String) -> Position { Position(playerNotation: name)! }

private func digits(_ values: Int...) -> DigitSet { DigitSet(values.map { Digit($0)! }) }

/// An empty grid (every candidate open), with `digits` removed from the candidates of
/// `cells`.
private func board(removing digits: DigitSet, from cells: [String]) -> CandidateGrid {
  var board = CandidateGrid(Grid())

  for name in cells {
    board.setCandidates(board[cell(name)].subtracting(digits), at: cell(name))
  }

  return board
}

private let rowOneOutsideFirstBox = ["r1c4", "r1c5", "r1c6", "r1c7", "r1c8", "r1c9"]

struct TechniqueTests {
  @Test func areOrderedFromSimplestToHardest() {
    #expect(Technique.allCases.sorted() == Technique.allCases)
    #expect(Technique.nakedSingle < .xWing)
    #expect(Technique.allCases.map(\.name).first == "naked single")
    #expect(Set(Technique.allCases.map(\.name)).count == Technique.allCases.count)
  }

  @Test(arguments: Technique.allCases)
  func findNothingOnAnEmptyGrid(technique: Technique) {
    var board = CandidateGrid(Grid())

    let found = board.apply(technique)

    #expect(found == false)
  }

  @Test func nakedSingle() {
    var board = CandidateGrid(Grid())
    board.setCandidates(digits(5), at: cell("r1c1"))

    let foundNakedSingle = board.apply(.nakedSingle)
    #expect(foundNakedSingle)

    #expect(board.digits[cell("r1c1")] == Digit(5))
    #expect(board[cell("r1c9")].contains(Digit(5)!) == false)
    #expect(board[cell("r9c1")].contains(Digit(5)!) == false)
  }

  @Test func hiddenSingle() {
    var board = board(removing: digits(7), from: ["r1c1", "r1c2", "r1c3"] + ["r1c5", "r1c6"])
    for name in ["r1c7", "r1c8", "r1c9"] {
      board.setCandidates(board[cell(name)].subtracting(digits(7)), at: cell(name))
    }

    let foundHiddenSingle = board.apply(.hiddenSingle)
    #expect(foundHiddenSingle)

    #expect(board.digits[cell("r1c4")] == Digit(7))
  }

  @Test func pointing() {
    // In the first box, 4 can only go in row 1, so row 1 loses it outside the box.
    let others = ["r2c1", "r2c2", "r2c3", "r3c1", "r3c2", "r3c3"]
    var board = board(removing: digits(4), from: others)

    let foundPointing = board.apply(.pointing)
    #expect(foundPointing)

    #expect(board[cell("r1c5")].contains(Digit(4)!) == false)
    #expect(board[cell("r1c1")].contains(Digit(4)!))
  }

  @Test func pointingDownAColumn() {
    // In the first box, 4 can only go in column 1.
    let others = ["r1c2", "r1c3", "r2c2", "r2c3", "r3c2", "r3c3"]
    var board = board(removing: digits(4), from: others)

    let foundPointing = board.apply(.pointing)
    #expect(foundPointing)

    #expect(board[cell("r5c1")].contains(Digit(4)!) == false)
  }

  @Test func boxLineReduction() {
    // In row 1, 4 can only go in the first box, so the rest of that box loses it.
    var board = board(removing: digits(4), from: rowOneOutsideFirstBox)

    let foundBoxLineReduction = board.apply(.boxLineReduction)
    #expect(foundBoxLineReduction)

    #expect(board[cell("r2c2")].contains(Digit(4)!) == false)
    #expect(board[cell("r1c2")].contains(Digit(4)!))
  }

  @Test func nakedPair() {
    var board = CandidateGrid(Grid())
    board.setCandidates(digits(1, 2), at: cell("r1c1"))
    board.setCandidates(digits(1, 2), at: cell("r1c5"))

    let foundNakedPair = board.apply(.nakedPair)
    #expect(foundNakedPair)

    #expect(board[cell("r1c9")].intersection(digits(1, 2)).isEmpty)
    #expect(board[cell("r1c1")] == digits(1, 2))
  }

  @Test func hiddenPair() {
    var board = board(removing: digits(1, 2), from: ["r1c3"] + rowOneOutsideFirstBox)

    let foundHiddenPair = board.apply(.hiddenPair)
    #expect(foundHiddenPair)

    #expect(board[cell("r1c1")] == digits(1, 2))
    #expect(board[cell("r1c2")] == digits(1, 2))
  }

  @Test func nakedTriple() {
    var board = CandidateGrid(Grid())
    board.setCandidates(digits(1, 2), at: cell("r1c1"))
    board.setCandidates(digits(2, 3), at: cell("r1c4"))
    board.setCandidates(digits(1, 3), at: cell("r1c7"))

    let foundNakedPair = board.apply(.nakedPair)
    #expect(foundNakedPair == false)
    let foundNakedTriple = board.apply(.nakedTriple)
    #expect(foundNakedTriple)

    #expect(board[cell("r1c9")].intersection(digits(1, 2, 3)).isEmpty)
  }

  @Test func hiddenTriple() {
    var board = board(removing: digits(1, 2, 3), from: rowOneOutsideFirstBox)

    let foundHiddenTriple = board.apply(.hiddenTriple)
    #expect(foundHiddenTriple)

    #expect(board[cell("r1c1")] == digits(1, 2, 3))
  }

  @Test func xWingOnRows() {
    // 5 can only go in columns 2 and 7 in rows 1 and 5: the rest of those columns lose it.
    let rowOne = ["r1c1", "r1c3", "r1c4", "r1c5", "r1c6", "r1c8", "r1c9"]
    let rowFive = rowOne.map { "r5" + $0.dropFirst(2) }
    var board = board(removing: digits(5), from: rowOne + rowFive)

    let foundXWing = board.apply(.xWing)
    #expect(foundXWing)

    #expect(board[cell("r2c2")].contains(Digit(5)!) == false)
    #expect(board[cell("r9c7")].contains(Digit(5)!) == false)
    #expect(board[cell("r1c2")].contains(Digit(5)!))
    #expect(board[cell("r5c7")].contains(Digit(5)!))
  }

  @Test func xWingOnColumns() {
    // The same, turned: 5 only in rows 2 and 7 of columns 1 and 5.
    let columnOne = ["r1c1", "r3c1", "r4c1", "r5c1", "r6c1", "r8c1", "r9c1"]
    let columnFive = columnOne.map { String($0.dropLast()) + "5" }
    var board = board(removing: digits(5), from: columnOne + columnFive)

    let foundXWing = board.apply(.xWing)
    #expect(foundXWing)

    #expect(board[cell("r2c9")].contains(Digit(5)!) == false)
    #expect(board[cell("r2c1")].contains(Digit(5)!))
  }
}

struct GraderTests {
  @Test func ratesTheSampleAsSinglesOnly() {
    let rating = Grader.hardestTechnique(toSolve: Sample.puzzle)

    #expect(rating.map { $0 <= .hiddenSingle } == true)
  }

  @Test func aSolvedGridNeedsNothingBeyondTheFloor() {
    #expect(Grader.hardestTechnique(toSolve: Sample.solution) == .nakedSingle)
  }

  @Test func puzzlesNeedingGuessesAreNotRated() throws {
    // Published by Arto Inkala as the hardest Sudoku: far beyond X-Wing.
    let inkala = try #require(
      Grid(
        "8........ ..36..... .7..9.2.. .5...7... ....457.. ...1...3. ..1....68 ..85...1. .9....4..")
    )

    #expect(Solver.countSolutions(of: inkala) == 1)
    #expect(Grader.hardestTechnique(toSolve: inkala) == nil)
  }

  @Test func gridsWithManySolutionsOrConflictsAreNotRated() throws {
    var conflicting = Grid()
    conflicting[cell("r1c1")] = Digit(1)
    conflicting[cell("r1c2")] = Digit(1)

    #expect(Grader.hardestTechnique(toSolve: Grid()) == nil)
    #expect(Grader.hardestTechnique(toSolve: conflicting) == nil)
  }
}
