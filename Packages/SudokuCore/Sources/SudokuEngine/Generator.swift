/// A generated puzzle and its unique solution.
public struct GeneratedPuzzle: Hashable, Sendable {
  /// The puzzle: the solution with digits removed.
  public let puzzle: Grid

  /// The one and only solution of ``puzzle``.
  public let solution: Grid
}

/// Makes new puzzles that have exactly one solution.
public enum Generator {
  /// The fewest givens any Sudoku with a unique solution can have.
  public static let minimumGivens = 17

  /// Generates a puzzle with about `givens` givens.
  ///
  /// Starts from a random complete grid and removes digits in random order, keeping a
  /// removal only if the solution stays unique. Below roughly 25 givens the target often
  /// can't be reached; the result then has the fewest givens this pass could leave.
  ///
  /// `givens` is clamped to `minimumGivens...81`.
  public static func generate(
    givens: Int,
    using rng: inout some RandomNumberGenerator
  ) -> GeneratedPuzzle {
    let target = min(max(givens, minimumGivens), 81)
    let solution = Solver.randomSolution(using: &rng)
    var puzzle = solution

    for position in Position.all.shuffled(using: &rng) {
      guard puzzle.filledCount > target else { break }

      let removed = puzzle[position]
      puzzle[position] = nil

      if Solver.countSolutions(of: puzzle, limit: 2) != 1 {
        puzzle[position] = removed
      }
    }

    return GeneratedPuzzle(puzzle: puzzle, solution: solution)
  }
}
