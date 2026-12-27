import SudokuEngine

/// One game session: a puzzle and the player's progress on it.
///
/// A value type with no knowledge of any interface. Front ends read its state and
/// send it commands.
public struct Game: Hashable, Sendable {
  /// The puzzle as it was given.
  ///
  /// Its digits are the givens.
  public let puzzle: Grid

  /// The digits placed by the player, only in cells that aren't givens.
  private var entries: Grid

  /// Starts a game on `puzzle`, with no digits placed yet.
  public init(puzzle: Grid) {
    self.puzzle = puzzle
    self.entries = Grid()
  }

  /// What the cell at `position` holds.
  public func cell(at position: Position) -> Cell {
    if let given = puzzle[position] { return .given(given) }
    if let entry = entries[position] { return .entry(entry) }

    return .empty
  }

  /// Places `digit` at `position`, replacing any digit the player put there before.
  ///
  /// Any digit is accepted, even one that breaks the rules: the game doesn't judge moves.
  /// - Throws: ``MoveError/cellIsGiven`` if `position` holds a given. The game is unchanged.
  public mutating func place(_ digit: Digit, at position: Position) throws(MoveError) {
    try ensureEditable(position)

    entries[position] = digit
  }

  /// Clears the digit the player put at `position`.
  ///
  /// Clearing an empty cell does nothing.
  /// - Throws: ``MoveError/cellIsGiven`` if `position` holds a given. The game is unchanged.
  public mutating func clear(at position: Position) throws(MoveError) {
    try ensureEditable(position)

    entries[position] = nil
  }

  private func ensureEditable(_ position: Position) throws(MoveError) {
    if puzzle[position] != nil { throw .cellIsGiven }
  }
}

/// Why the game refused a move.
public enum MoveError: Error, Hashable, Sendable {
  /// The cell is part of the puzzle and can never change.
  case cellIsGiven
}

extension Game {
  /// A fixed puzzle to play until puzzles are generated.
  public static let sample = Game(
    puzzle: Grid(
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
      """)!)
}
