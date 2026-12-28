import Testing

@testable import SudokuEngine

/// The sample puzzle used across tests, and its solution.
enum Sample {
  static let puzzle = Grid(
    """
    53..7....
    6..195...
    .98....6.
    8...6...3
    4..8.3..1
    7...2...6
    .6....28.
    ...419..5
    ....8..79
    """)!

  static let solution = Grid(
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
}

struct UnitTests {
  @Test func thereAreTwentySevenUnitsOfNineCells() {
    #expect(Position.units.count == 27)
    #expect(Position.units.allSatisfy { Set($0).count == 9 })
  }

  @Test func everyCellIsInExactlyOneRowColumnAndBox() {
    for position in Position.all {
      #expect(Position.rows.filter { $0.contains(position) }.count == 1)
      #expect(Position.columns.filter { $0.contains(position) }.count == 1)
      #expect(Position.boxes.filter { $0.contains(position) }.count == 1)
    }
  }

  @Test func unitsAreOrdered() throws {
    let r2c1 = try #require(Position(row: 1, column: 0))
    let r1c2 = try #require(Position(row: 0, column: 1))

    #expect(Position.rows[1].first == r2c1)
    #expect(Position.columns[1].first == r1c2)
    #expect(Position.boxes[0].map(\.index) == [0, 1, 2, 9, 10, 11, 18, 19, 20])
  }
}

struct SolvedTests {
  @Test func aValidFullGridIsSolved() {
    #expect(Sample.solution.isSolved)
  }

  @Test func theSolutionMatchesThePuzzle() {
    for position in Position.all {
      if let given = Sample.puzzle[position] {
        #expect(Sample.solution[position] == given)
      }
    }
  }

  @Test func anIncompleteGridIsNotSolved() throws {
    var grid = Sample.solution
    grid[try #require(Position(index: 40))] = nil

    #expect(grid.isSolved == false)
    #expect(Sample.puzzle.isSolved == false)
  }

  @Test func aDuplicateInARowIsNotSolved() throws {
    var grid = Sample.solution
    let r1c1 = try #require(Position(row: 0, column: 0))
    let r1c2 = try #require(Position(row: 0, column: 1))

    grid[r1c1] = grid[r1c2]

    #expect(grid.isSolved == false)
  }

  @Test func repeatsInABoxAreNotSolved() throws {
    // Row r is 1...9 shifted by r: every row and column holds each digit once,
    // but the top-left box holds 1, 2, 3 three times each.
    let text = (0..<9).map { row in
      (0..<9).map { column in String((row + column) % 9 + 1) }.joined()
    }.joined()

    let grid = try #require(Grid(text))

    #expect(grid.filledCount == 81)
    #expect(grid.isSolved == false)
  }
}

struct ConflictTests {
  @Test func aValidGridHasNoConflicts() {
    #expect(Sample.puzzle.conflicts.isEmpty)
    #expect(Sample.solution.conflicts.isEmpty)
    #expect(Grid().conflicts.isEmpty)
  }

  @Test func flagsEveryCellOfARepeatInARowColumnOrBox() throws {
    var grid = Grid()
    let five = Digit(5)!
    let r1c1 = try #require(Position(row: 0, column: 0))
    let r1c9 = try #require(Position(row: 0, column: 8))  // same row
    let r9c1 = try #require(Position(row: 8, column: 0))  // same column
    let r2c2 = try #require(Position(row: 1, column: 1))  // same box
    let r5c5 = try #require(Position(row: 4, column: 4))  // unrelated
    for position in [r1c1, r1c9, r9c1, r2c2, r5c5] { grid[position] = five }

    #expect(grid.conflicts == [r1c1, r1c9, r9c1, r2c2])
  }

  @Test func differentDigitsDontConflict() throws {
    var grid = Grid()
    grid[try #require(Position(row: 0, column: 0))] = Digit(1)
    grid[try #require(Position(row: 0, column: 1))] = Digit(2)

    #expect(grid.conflicts.isEmpty)
  }
}
