import Testing

@testable import SudokuEngine

struct SolverTests {
  @Test func solvesTheSample() {
    #expect(Solver.solve(Sample.puzzle) == Sample.solution)
    #expect(Solver.countSolutions(of: Sample.puzzle) == 1)
  }

  @Test func aSolvedGridIsItsOwnSolution() {
    #expect(Solver.solve(Sample.solution) == Sample.solution)
    #expect(Solver.countSolutions(of: Sample.solution) == 1)
  }

  @Test func countsNoFurtherThanTheLimit() {
    #expect(Solver.countSolutions(of: Grid(), limit: 2) == 2)
    #expect(Solver.countSolutions(of: Grid(), limit: 5) == 5)
    #expect(Solver.countSolutions(of: Grid(), limit: 0) == 0)
  }

  @Test func findsSeveralSolutionsWhenThePuzzleIsAmbiguous() {
    // Without any 1 or 2, swapping every 1 with every 2 gives a second solution.
    var grid = Sample.solution

    for position in Position.all where [Digit(1), Digit(2)].contains(grid[position]) {
      grid[position] = nil
    }

    #expect(Solver.countSolutions(of: grid) == 2)
  }

  @Test func rejectsGivensThatBreakTheRules() throws {
    var grid = Grid()
    grid[try #require(Position(row: 0, column: 0))] = Digit(4)
    grid[try #require(Position(row: 0, column: 5))] = Digit(4)

    #expect(Solver.solve(grid) == nil)
    #expect(Solver.countSolutions(of: grid) == 0)
  }

  @Test func reportsAPuzzleWithNoSolution() throws {
    // Row 1 holds 1...8, and a 9 in column 9 leaves r1c9 without a candidate.
    let grid = try #require(
      Grid("12345678." + "........9" + String(repeating: ".", count: 63)))

    #expect(Solver.solve(grid) == nil)
    #expect(Solver.countSolutions(of: grid) == 0)
  }

  @Test func randomSolutionsAreValidAndDependOnTheSeed() {
    var first = SeededGenerator(seed: 1)
    var again = SeededGenerator(seed: 1)
    var other = SeededGenerator(seed: 2)

    let grid = Solver.randomSolution(using: &first)

    #expect(grid.isSolved)
    #expect(Solver.randomSolution(using: &again) == grid)
    #expect(Solver.randomSolution(using: &other) != grid)
  }
}

struct GeneratorTests {
  @Test(arguments: [40, 33, 27])
  func puzzlesHaveExactlyOneSolution(givens: Int) {
    for seed in UInt64(1)...5 {
      var rng = SeededGenerator(seed: seed)

      let generated = Generator.generate(givens: givens, using: &rng)

      #expect(generated.solution.isSolved)
      #expect(Solver.countSolutions(of: generated.puzzle) == 1)
      #expect(Solver.solve(generated.puzzle) == generated.solution)
    }
  }

  @Test func givensComeFromTheSolution() {
    var rng = SeededGenerator(seed: 7)

    let generated = Generator.generate(givens: 33, using: &rng)

    for position in Position.all {
      if let given = generated.puzzle[position] {
        #expect(generated.solution[position] == given)
      }
    }
  }

  @Test func reachesReachableTargetsExactly() {
    for seed in UInt64(1)...5 {
      var rng = SeededGenerator(seed: seed)

      #expect(Generator.generate(givens: 40, using: &rng).puzzle.filledCount == 40)
      #expect(Generator.generate(givens: 33, using: &rng).puzzle.filledCount == 33)
    }
  }

  @Test func clampsTheTarget() {
    var rng = SeededGenerator(seed: 3)

    #expect(Generator.generate(givens: 200, using: &rng).puzzle.filledCount == 81)

    let sparse = Generator.generate(givens: 0, using: &rng).puzzle
    #expect(sparse.filledCount >= Generator.minimumGivens)
    #expect(Solver.countSolutions(of: sparse) == 1)
  }

  @Test func sameSeedSamePuzzleOtherwiseDifferent() {
    var first = SeededGenerator(seed: 42)
    var again = SeededGenerator(seed: 42)
    var other = SeededGenerator(seed: 43)

    let puzzle = Generator.generate(givens: 33, using: &first)

    #expect(Generator.generate(givens: 33, using: &again) == puzzle)
    #expect(Generator.generate(givens: 33, using: &other) != puzzle)
  }
}
