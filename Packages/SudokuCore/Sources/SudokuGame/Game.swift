import SudokuEngine

/// One game session: a puzzle and the player's progress on it.
///
/// A value type with no knowledge of any interface. Front ends read its state and
/// send it commands.
public struct Game: Hashable, Codable, Sendable {
  /// The puzzle as it was given.
  ///
  /// Its digits are the givens.
  public let puzzle: Grid

  /// The level the game was started at.
  public let difficulty: Difficulty

  /// The digits placed by the player, only in cells that aren't givens.
  private var entries: Grid

  /// Starts a game on `puzzle`, with no digits placed yet.
  public init(puzzle: Grid, difficulty: Difficulty) {
    self.puzzle = puzzle
    self.difficulty = difficulty
    self.entries = Grid()
  }

  /// What the cell at `position` holds.
  public func cell(at position: Position) -> Cell {
    if let given = puzzle[position] { return .given(given) }
    if let entry = entries[position] { return .entry(entry) }

    return .empty
  }

  /// The grid as the player sees it: the givens plus the player's digits.
  public var board: Grid {
    var board = puzzle

    for position in Position.all where puzzle[position] == nil {
      board[position] = entries[position]
    }

    return board
  }

  /// Whether the puzzle is solved.
  ///
  /// A solved game is over: it refuses every further move.
  public var isSolved: Bool { board.isSolved }

  /// Whether the player has work they would lose by starting over.
  ///
  /// True when at least one of the player's digits is on the board and the puzzle isn't
  /// solved. An untouched game (or one whose digits were all cleared) and a solved game
  /// can be replaced without asking.
  public var isInProgress: Bool {
    entries.filledCount > 0 && isSolved == false
  }

  /// Places `digit` at `position`, replacing any digit the player put there before.
  ///
  /// Any digit is accepted, even one that breaks the rules: the game doesn't judge moves.
  /// - Throws: ``MoveError/cellIsGiven`` if `position` holds a given, or
  ///   ``MoveError/gameIsOver`` if the puzzle is solved. The game is unchanged.
  public mutating func place(_ digit: Digit, at position: Position) throws(MoveError) {
    try ensureEditable(position)

    entries[position] = digit
  }

  /// Clears the digit the player put at `position`.
  ///
  /// Clearing an empty cell does nothing.
  /// - Throws: ``MoveError/cellIsGiven`` if `position` holds a given, or
  ///   ``MoveError/gameIsOver`` if the puzzle is solved. The game is unchanged.
  public mutating func clear(at position: Position) throws(MoveError) {
    try ensureEditable(position)

    entries[position] = nil
  }

  private func ensureEditable(_ position: Position) throws(MoveError) {
    if isSolved { throw .gameIsOver }
    if puzzle[position] != nil { throw .cellIsGiven }
  }
}

/// Why the game refused a move.
public enum MoveError: Error, Hashable, Sendable {
  /// The cell is part of the puzzle and can never change.
  case cellIsGiven

  /// The puzzle is solved, so the grid can no longer change.
  case gameIsOver
}

extension Game {
  /// Starts a game at `difficulty` on a newly generated puzzle with a single solution.
  ///
  /// Pass a ``SeededGenerator`` to get the same puzzle every time.
  public static func generate(
    _ difficulty: Difficulty,
    using rng: inout some RandomNumberGenerator
  ) -> Game {
    let generated = Generator.generate(givens: difficulty.givens, using: &rng)

    return Game(puzzle: generated.puzzle, difficulty: difficulty)
  }

  /// Starts a game on a newly generated puzzle, without blocking the caller.
  ///
  /// Generation runs on the concurrent pool, so a front end's main thread stays
  /// responsive while the puzzle is prepared.
  @concurrent
  public static func generate(_ difficulty: Difficulty) async -> Game {
    var rng = SystemRandomNumberGenerator()

    return generate(difficulty, using: &rng)
  }

  /// A fixed puzzle with a known solution, for tests and examples, labelled Medium.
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
      """)!,
    difficulty: .medium
  )
}

extension Game {
  private enum CodingKeys: String, CodingKey {
    case puzzle
    case difficulty
    case entries
  }

  /// Decodes a saved game, rejecting one where the player's digits sit on givens.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let puzzle = try container.decode(Grid.self, forKey: .puzzle)
    let entries = try container.decode(Grid.self, forKey: .entries)

    let clashes = Position.all.contains { puzzle[$0] != nil && entries[$0] != nil }

    guard clashes == false else {
      throw DecodingError.dataCorruptedError(
        forKey: .entries, in: container, debugDescription: "A placed digit sits on a given.")
    }

    self.puzzle = puzzle
    self.difficulty = try container.decode(Difficulty.self, forKey: .difficulty)
    self.entries = entries
  }
}
