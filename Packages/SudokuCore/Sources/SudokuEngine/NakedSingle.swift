/// A naked single: an empty cell whose row, column and box already hold eight different
/// digits between them, so only one digit can go there.
///
/// Unlike the ``Grader``, which only applies the technique, this says why it works, so a
/// front end can explain the step to a player.
public struct NakedSingle: Hashable, Sendable {
  /// The cell with a single candidate left.
  public let position: Position

  /// The only digit the cell can hold.
  public let digit: Digit

  /// The digits the cell sees in its row.
  public let rowDigits: DigitSet

  /// The digits it sees in its column and not already in its row.
  public let columnDigits: DigitSet

  /// The digits it sees in its box and nowhere on its row or column.
  public let boxDigits: DigitSet

  /// The naked single at `position` in `grid`.
  ///
  /// Returns `nil` if the cell holds a digit or has another number of candidates.
  public init?(at position: Position, in grid: Grid) {
    guard grid[position] == nil else { return nil }

    let row = DigitSet(Position.rows[position.row].compactMap { grid[$0] })
    let column = DigitSet(Position.columns[position.column].compactMap { grid[$0] })
    let box = DigitSet(Position.boxes[position.box].compactMap { grid[$0] })
    let left = DigitSet.all.subtracting(row).subtracting(column).subtracting(box)

    guard left.count == 1 else { return nil }

    self.position = position
    self.digit = left.min()!
    self.rowDigits = row
    self.columnDigits = column.subtracting(row)
    self.boxDigits = box.subtracting(row).subtracting(column)
  }

  /// Every naked single in `grid`, in row-major order.
  public static func all(in grid: Grid) -> [NakedSingle] {
    Position.all.compactMap { NakedSingle(at: $0, in: grid) }
  }
}

extension Grid {
  /// The digits that can still go at `position` without repeating in its row, column or
  /// box; empty for a cell that holds a digit.
  public func candidates(at position: Position) -> DigitSet {
    guard self[position] == nil else { return DigitSet() }

    return DigitSet.all.subtracting(DigitSet(position.peers.compactMap { self[$0] }))
  }
}
