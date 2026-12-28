import SudokuEngine

/// How hard a game is, chosen by the player when starting it.
///
/// A level is the range of solving techniques its puzzles need, so the hardest step of an
/// Easy puzzle is always simpler than any Medium one's. Easier levels also keep more
/// givens, so the board is quicker to read.
public enum Difficulty: String, CaseIterable, Hashable, Codable, Sendable {
  case easy
  case medium
  case hard

  /// The range the hardest technique of a puzzle at this level lies in.
  ///
  /// The ranges follow one another, so each level needs something the one below doesn't.
  public var techniques: ClosedRange<Technique> {
    switch self {
    case .easy: .nakedSingle ... .hiddenSingle
    case .medium: .pointing ... .hiddenPair
    case .hard: .nakedTriple ... .xWing
    }
  }

  /// The fewest givens a puzzle at this level starts with (to tune by playing).
  public var fewestGivens: Int {
    switch self {
    case .easy: 36
    case .medium: 28
    case .hard: Generator.minimumGivens
    }
  }

  /// The level's name, capitalised, like "Medium".
  public var name: String {
    rawValue.prefix(1).uppercased() + rawValue.dropFirst()
  }
}
