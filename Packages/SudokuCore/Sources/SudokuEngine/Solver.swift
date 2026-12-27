/// Finds and counts the solutions of a grid by backtracking.
///
/// Always fills the empty cell with the fewest candidates first, which keeps the search
/// small enough for generation to check uniqueness after every removal.
public enum Solver {
  /// The number of solutions of `grid`, counting no further than `limit`.
  ///
  /// Use a `limit` of 2 to ask "is the solution unique?" cheaply. A grid whose digits
  /// already break the rules has no solution.
  public static func countSolutions(of grid: Grid, limit: Int = 2) -> Int {
    guard var search = Search(grid) else { return 0 }

    var unused = SeededGenerator(seed: 0)
    search.run(limit: limit, shuffling: false, using: &unused)

    return search.count
  }

  /// The first solution of `grid` (in digit order), or `nil` if it has none.
  public static func solve(_ grid: Grid) -> Grid? {
    guard var search = Search(grid) else { return nil }

    var unused = SeededGenerator(seed: 0)
    search.run(limit: 1, shuffling: false, using: &unused)

    return search.firstSolution
  }

  /// A random complete, valid grid.
  public static func randomSolution(using rng: inout some RandomNumberGenerator) -> Grid {
    var search = Search(Grid())!
    search.run(limit: 1, shuffling: true, using: &rng)

    return search.firstSolution!
  }
}

/// The backtracking search itself, on plain integers for speed.
///
/// Digits are stored as 1...9 (0 for empty). Each row, column and box keeps a bit mask
/// of the digits it already holds, so a cell's candidates are one OR away.
private struct Search {
  private var values: [Int]
  private var rowMasks = [UInt16](repeating: 0, count: 9)
  private var columnMasks = [UInt16](repeating: 0, count: 9)
  private var boxMasks = [UInt16](repeating: 0, count: 9)

  private(set) var count = 0
  private(set) var firstSolution: Grid?

  /// Returns `nil` if the grid's digits already break the rules.
  init?(_ grid: Grid) {
    values = Position.all.map { grid[$0]?.rawValue ?? 0 }

    for position in Position.all where values[position.index] != 0 {
      let bit = Self.bit(values[position.index])

      guard isFree(bit, at: position) else { return nil }

      mark(bit, at: position)
    }
  }

  mutating func run(limit: Int, shuffling: Bool, using rng: inout some RandomNumberGenerator) {
    guard count < limit else { return }

    guard let (position, candidates) = mostConstrainedCell() else {
      record()
      return
    }

    var digits = (1...9).filter { candidates & Self.bit($0) != 0 }
    if shuffling { digits.shuffle(using: &rng) }

    for digit in digits {
      let bit = Self.bit(digit)
      values[position.index] = digit
      mark(bit, at: position)

      run(limit: limit, shuffling: shuffling, using: &rng)

      unmark(bit, at: position)
      values[position.index] = 0

      if count >= limit { return }
    }
  }

  /// The empty cell with the fewest candidates, or `nil` if the grid is full.
  ///
  /// A cell with no candidate comes back with an empty mask, so the caller tries
  /// nothing and backtracks.
  private func mostConstrainedCell() -> (Position, UInt16)? {
    var best: (Position, UInt16)?
    var bestCount = 10

    for position in Position.all where values[position.index] == 0 {
      let candidates = candidates(at: position)
      let count = candidates.nonzeroBitCount

      if count < bestCount {
        best = (position, candidates)
        bestCount = count

        if count <= 1 { break }
      }
    }

    return best
  }

  private mutating func record() {
    count += 1

    if firstSolution == nil {
      var grid = Grid()
      for position in Position.all { grid[position] = Digit(values[position.index]) }
      firstSolution = grid
    }
  }

  private func candidates(at position: Position) -> UInt16 {
    let used = rowMasks[position.row] | columnMasks[position.column] | boxMasks[position.box]

    return ~used & Self.allDigits
  }

  private func isFree(_ bit: UInt16, at position: Position) -> Bool {
    candidates(at: position) & bit != 0
  }

  private mutating func mark(_ bit: UInt16, at position: Position) {
    rowMasks[position.row] |= bit
    columnMasks[position.column] |= bit
    boxMasks[position.box] |= bit
  }

  private mutating func unmark(_ bit: UInt16, at position: Position) {
    rowMasks[position.row] &= ~bit
    columnMasks[position.column] &= ~bit
    boxMasks[position.box] &= ~bit
  }

  private static let allDigits: UInt16 = 0b11_1111_1110

  private static func bit(_ digit: Int) -> UInt16 { 1 << digit }
}
