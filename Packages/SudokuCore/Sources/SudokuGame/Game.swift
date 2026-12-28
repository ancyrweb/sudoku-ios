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

  /// The player's notes, by position index.
  ///
  /// Kept under a placed digit, but hidden.
  private var notes: [DigitSet]

  /// How long the player has spent on this game so far.
  ///
  /// The game has no clock of its own: front ends report the time with ``spend(_:)``.
  public private(set) var elapsed: Duration

  /// Starts a game on `puzzle`, with no digits placed yet and no time spent.
  public init(puzzle: Grid, difficulty: Difficulty) {
    self.puzzle = puzzle
    self.difficulty = difficulty
    self.elapsed = .zero
    self.entries = Grid()
    self.notes = Array(repeating: DigitSet(), count: 81)
  }

  /// What the cell at `position` holds.
  public func cell(at position: Position) -> Cell {
    if let given = puzzle[position] { return .given(given) }
    if let entry = entries[position] { return .entry(entry) }

    return .empty
  }

  /// The notes the player can see at `position`.
  ///
  /// Only an empty cell shows its notes: under a placed digit they are kept but hidden,
  /// and givens never have any.
  public func notes(at position: Position) -> DigitSet {
    cell(at: position) == .empty ? notes[position.index] : DigitSet()
  }

  /// The grid as the player sees it: the givens plus the player's digits.
  public var board: Grid {
    var board = puzzle

    for position in Position.all where puzzle[position] == nil {
      board[position] = entries[position]
    }

    return board
  }

  /// The cells, givens included, whose digit is repeated in their row, column or box.
  ///
  /// Only the rules are checked, never the solution, and notes are never in conflict.
  public var conflicts: Set<Position> { board.conflicts }

  /// Whether the puzzle is solved.
  ///
  /// A solved game is over: it refuses every further move.
  public var isSolved: Bool { board.isSolved }

  /// Whether the player has work they would lose by starting over.
  ///
  /// True when the player has placed a digit or taken a note and the puzzle isn't
  /// solved. An untouched game (or one where everything was cleared) and a solved game
  /// can be replaced without asking.
  public var isInProgress: Bool {
    let hasWork = entries.filledCount > 0 || notes.contains { $0.isEmpty == false }

    return hasWork && isSolved == false
  }

  /// Counts `time` as spent on this game.
  ///
  /// Front ends call it while the player is in the game. Once the puzzle is solved the
  /// time no longer moves, and a negative `time` is ignored.
  public mutating func spend(_ time: Duration) {
    guard isSolved == false, time > .zero else { return }

    elapsed += time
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

  /// Clears the digit the player put at `position`, bringing its notes back; in a cell
  /// without a digit, removes the notes instead.
  ///
  /// Clearing a cell with neither does nothing.
  /// - Throws: ``MoveError/cellIsGiven`` if `position` holds a given, or
  ///   ``MoveError/gameIsOver`` if the puzzle is solved. The game is unchanged.
  public mutating func clear(at position: Position) throws(MoveError) {
    try ensureEditable(position)

    if entries[position] != nil {
      entries[position] = nil
    } else {
      notes[position.index] = DigitSet()
    }
  }

  /// The cells that rule `digit` out at `position`: those of its row, column and box
  /// that hold it, givens and the player's digits alike, in reading order.
  ///
  /// Only the rules are checked, never the solution.
  public func cells(rulingOut digit: Digit, at position: Position) -> [Position] {
    let board = board

    return position.peers.filter { board[$0] == digit }.sorted { $0.index < $1.index }
  }

  /// Adds `digit` to the notes at `position`, or removes it if it's already there.
  ///
  /// A note can't be added for a digit that already stands in the cell's row, column or
  /// box. Removing a note is always possible, also one that a digit placed later ruled
  /// out.
  /// - Throws: ``MoveError/cellIsGiven`` if `position` holds a given,
  ///   ``MoveError/cellHasDigit`` if the player placed a digit there,
  ///   ``MoveError/gameIsOver`` if the puzzle is solved, or
  ///   ``MoveError/noteIsRuledOut(_:by:)`` with the cells that hold `digit`. The game is
  ///   unchanged.
  public mutating func toggleNote(_ digit: Digit, at position: Position) throws(MoveError) {
    try ensureEditable(position)

    guard entries[position] == nil else { throw .cellHasDigit }

    if notes[position.index].contains(digit) == false {
      let holders = cells(rulingOut: digit, at: position)

      guard holders.isEmpty else { throw .noteIsRuledOut(digit, by: holders) }
    }

    notes[position.index].toggle(digit)
  }

  /// Reveals the right digit in one cell picked at random, and returns where.
  ///
  /// The cell is picked among the empty ones or, once the grid is full, among those
  /// holding a wrong digit. The digit is placed like one of the player's: it can be
  /// changed or cleared afterwards. This is the only move that looks at the solution.
  /// - Throws: ``MoveError/gameIsOver`` if the puzzle is solved, or
  ///   ``MoveError/puzzleHasNoSolution`` if there is nothing to reveal. The game is
  ///   unchanged.
  @discardableResult
  public mutating func revealHint(
    using rng: inout some RandomNumberGenerator
  ) throws(MoveError) -> Position {
    if isSolved { throw .gameIsOver }

    guard let solution = Solver.solve(puzzle) else { throw .puzzleHasNoSolution }

    let board = board
    let empty = Position.all.filter { board[$0] == nil }
    let candidates = empty.isEmpty ? Position.all.filter { board[$0] != solution[$0] } : empty

    // Never empty: a full grid that isn't solved differs from the solution somewhere.
    let position = candidates.randomElement(using: &rng)!
    entries[position] = solution[position]

    return position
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

  /// Notes can't change while a digit sits in the cell.
  case cellHasDigit

  /// The puzzle can't be solved, so no digit can be revealed.
  case puzzleHasNoSolution

  /// The digit can't be noted: it already stands in the cell's row, column or box, in
  /// the cells given here in reading order.
  case noteIsRuledOut(Digit, by: [Position])
}

extension Game {
  /// Starts a game at `difficulty` on a newly generated puzzle with a single solution.
  ///
  /// The puzzle is solvable by logic alone, and its hardest step is one of the level's
  /// ``Difficulty/techniques``.
  /// Pass a ``SeededGenerator`` to get the same puzzle every time.
  public static func generate(
    _ difficulty: Difficulty,
    using rng: inout some RandomNumberGenerator
  ) -> Game {
    let generated = Generator.generate(
      rated: difficulty.techniques, keeping: difficulty.fewestGivens, using: &rng)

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
    case notes
    case elapsed = "elapsedMilliseconds"
  }

  /// Encodes the game.
  ///
  /// Notes are written only for cells that have some, keyed like `"r1c3": "125"`. The
  /// time spent is written in whole milliseconds.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(puzzle, forKey: .puzzle)
    try container.encode(difficulty, forKey: .difficulty)
    try container.encode(entries, forKey: .entries)

    let written = Position.all.filter { notes[$0.index].isEmpty == false }
    let byCell = Dictionary(uniqueKeysWithValues: written.map { ($0.description, notes[$0.index]) })

    try container.encode(byCell, forKey: .notes)

    let (seconds, attoseconds) = elapsed.components

    try container.encode(seconds * 1000 + attoseconds / 1_000_000_000_000_000, forKey: .elapsed)
  }

  /// Decodes a saved game.
  ///
  /// Rejects a game where the player's digits or notes sit on givens, or with a negative
  /// time. Games saved before notes or the time existed decode with no notes and no time
  /// spent.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let puzzle = try container.decode(Grid.self, forKey: .puzzle)
    let entries = try container.decode(Grid.self, forKey: .entries)
    let byCell = try container.decodeIfPresent([String: DigitSet].self, forKey: .notes) ?? [:]

    let clashes = Position.all.contains { puzzle[$0] != nil && entries[$0] != nil }

    guard clashes == false else {
      throw DecodingError.dataCorruptedError(
        forKey: .entries, in: container, debugDescription: "A placed digit sits on a given.")
    }

    var notes = Array(repeating: DigitSet(), count: 81)

    for (cell, digits) in byCell {
      guard let position = Position(playerNotation: cell), puzzle[position] == nil else {
        throw DecodingError.dataCorruptedError(
          forKey: .notes, in: container, debugDescription: "Notes on a given or no cell: \(cell)")
      }

      notes[position.index] = digits
    }

    let milliseconds = try container.decodeIfPresent(Int64.self, forKey: .elapsed) ?? 0

    guard milliseconds >= 0 else {
      throw DecodingError.dataCorruptedError(
        forKey: .elapsed, in: container, debugDescription: "A negative time spent.")
    }

    self.puzzle = puzzle
    self.elapsed = .milliseconds(milliseconds)
    self.difficulty = try container.decode(Difficulty.self, forKey: .difficulty)
    self.entries = entries
    self.notes = notes
  }
}
