import SudokuEngine

/// What stands out on the board for a focused cell.
///
/// Front ends decide how it looks.
/// The focus itself is front-end state; this only applies the game's rules to it: the
/// focused cell's peers (S2), and the other cells and notes holding its digit (S9).
public struct Highlights: Hashable, Sendable {
  /// The focused cell, if any.
  public let focus: Position?

  /// The digit in the focused cell, if it holds one: the digit to spot everywhere.
  public let digit: Digit?

  private let cellsWithDigit: Set<Position>

  /// Whether `position` shares a row, column or box with the focused cell.
  public func isPeer(_ position: Position) -> Bool {
    focus.map(position.isPeer) ?? false
  }

  /// Whether `position` is another cell holding the focused cell's digit.
  public func holdsDigit(_ position: Position) -> Bool {
    cellsWithDigit.contains(position)
  }

  /// Whether `digit` should stand out in cells' notes.
  public func emphasizes(note digit: Digit) -> Bool {
    digit == self.digit
  }

  fileprivate init(focus: Position?, digit: Digit?, cellsWithDigit: Set<Position>) {
    self.focus = focus
    self.digit = digit
    self.cellsWithDigit = cellsWithDigit
  }
}

extension Game {
  /// What stands out when `focus` is the focused cell.
  ///
  /// Focusing an empty cell highlights no digit.
  public func highlights(focus: Position?) -> Highlights {
    guard let focus, let digit = cell(at: focus).digit else {
      return Highlights(focus: focus, digit: nil, cellsWithDigit: [])
    }

    let others = Position.all.filter { $0 != focus && cell(at: $0).digit == digit }

    return Highlights(focus: focus, digit: digit, cellsWithDigit: Set(others))
  }
}
