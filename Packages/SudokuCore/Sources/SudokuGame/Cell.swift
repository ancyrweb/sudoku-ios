import SudokuEngine

/// What a cell holds, from the player's point of view.
public enum Cell: Hashable, Sendable {
  /// Nothing yet.
  case empty
  /// Part of the puzzle. Can never be changed.
  case given(Digit)
  /// Placed by the player.
  case entry(Digit)

  /// The digit in the cell, whoever put it there.
  public var digit: Digit? {
    switch self {
    case .empty: nil
    case .given(let digit), .entry(let digit): digit
    }
  }

  /// Whether the digit is part of the puzzle.
  public var isGiven: Bool {
    if case .given = self { true } else { false }
  }
}
