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
  static let levels: [ClosedRange<Technique>] = [
    .nakedSingle ... .hiddenSingle, .pointing ... .hiddenPair, .nakedTriple ... .xWing,
  ]

  @Test(arguments: levels)
  func puzzlesNeedATechniqueOfTheirRatingAndHaveOneSolution(rating: ClosedRange<Technique>) {
    for seed in UInt64(1)...3 {
      var rng = SeededGenerator(seed: seed)

      let generated = Generator.generate(rated: rating, using: &rng)

      let hardest = Grader.hardestTechnique(toSolve: generated.puzzle)
      #expect(hardest.map(rating.contains) == true)
      #expect(generated.solution.isSolved)
      #expect(Solver.countSolutions(of: generated.puzzle) == 1)
      #expect(Solver.solve(generated.puzzle) == generated.solution)
    }
  }

  @Test func givensComeFromTheSolution() {
    var rng = SeededGenerator(seed: 7)

    let generated = Generator.generate(rated: .pointing ... .hiddenPair, using: &rng)

    for position in Position.all {
      if let given = generated.puzzle[position] {
        #expect(generated.solution[position] == given)
      }
    }
  }

  @Test func keepsTheFloorOfGivens() {
    var rng = SeededGenerator(seed: 3)

    let generated = Generator.generate(
      rated: .nakedSingle ... .hiddenSingle, keeping: 40, using: &rng)

    #expect(generated.puzzle.filledCount == 40)
    #expect(
      Generator.generate(rated: .nakedSingle ... .xWing, keeping: 81, using: &rng).puzzle
        .filledCount == 81)
  }

  @Test func sameSeedSamePuzzleOtherwiseDifferent() {
    var first = SeededGenerator(seed: 42)
    var again = SeededGenerator(seed: 42)
    var other = SeededGenerator(seed: 43)
    let rating = Technique.pointing ... .hiddenPair

    let puzzle = Generator.generate(rated: rating, using: &first)

    #expect(Generator.generate(rated: rating, using: &again) == puzzle)
    #expect(Generator.generate(rated: rating, using: &other) != puzzle)
  }
}
