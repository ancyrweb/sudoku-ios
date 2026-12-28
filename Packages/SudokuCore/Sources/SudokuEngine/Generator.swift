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

  /// Generates a puzzle whose hardest needed technique lies in `rating`, with at least
  /// `floor` givens.
  ///
  /// Starts from a random complete grid and removes digits in random order, keeping a
  /// removal only while ``Grader`` still solves the puzzle with techniques up to
  /// `rating.upperBound` (a puzzle solved by logic alone has a unique solution and never
  /// needs guessing). When the result is easier than `rating.lowerBound`, starts over.
  ///
  /// Hard ratings take the most tries: about 0.15 s on average in release, rarely past
  /// half a second. The floor must leave room for the rating: with 40 givens no puzzle
  /// needs an X-Wing, and the search would never end.
  public static func generate(
    rated rating: ClosedRange<Technique>,
    keeping floor: Int = minimumGivens,
    using rng: inout some RandomNumberGenerator
  ) -> GeneratedPuzzle {
    var attempt = dig(rated: rating, keeping: floor, using: &rng)

    while rating.contains(attempt.hardest) == false {
      attempt = dig(rated: rating, keeping: floor, using: &rng)
    }

    return attempt.generated
  }

  /// One try: a random grid, dug while the rating stays at most `rating.upperBound`.
  private static func dig(
    rated rating: ClosedRange<Technique>,
    keeping floor: Int,
    using rng: inout some RandomNumberGenerator
  ) -> (generated: GeneratedPuzzle, hardest: Technique) {
    let solution = Solver.randomSolution(using: &rng)
    var puzzle = solution
    var hardest = Technique.nakedSingle

    for position in Position.all.shuffled(using: &rng) {
      guard puzzle.filledCount > floor else { break }

      let removed = puzzle[position]
      puzzle[position] = nil

      // The solver rules out most bad removals faster than the grader could.
      if Solver.countSolutions(of: puzzle, limit: 2) == 1,
        let rated = Grader.hardestTechnique(toSolve: puzzle), rated <= rating.upperBound
      {
        hardest = rated
      } else {
        puzzle[position] = removed
      }
    }

    return (GeneratedPuzzle(puzzle: puzzle, solution: solution), hardest)
  }
}
