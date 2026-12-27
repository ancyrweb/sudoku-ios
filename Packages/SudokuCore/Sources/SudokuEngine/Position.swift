/// The location of a cell in the grid.
///
/// Rows and columns are 0-based, in 0...8.
public struct Position: Hashable, Codable, Sendable, CustomStringConvertible {
  /// The row, from 0 (top) to 8 (bottom).
  public let row: Int

  /// The column, from 0 (left) to 8 (right).
  public let column: Int

  /// Returns `nil` unless both `row` and `column` are in 0...8.
  public init?(row: Int, column: Int) {
    guard (0..<9).contains(row), (0..<9).contains(column) else { return nil }

    self.row = row
    self.column = column
  }

  /// Creates the position at `index` in row-major order (0...80).
  public init?(index: Int) {
    guard (0..<81).contains(index) else { return nil }

    self.row = index / 9
    self.column = index % 9
  }

  /// Row-major index, in 0...80.
  public var index: Int { row * 9 + column }

  /// The 3×3 box this cell belongs to, numbered 0...8 left to right, top to bottom.
  public var box: Int { (row / 3) * 3 + column / 3 }

  /// All 81 positions, in row-major order.
  public static let all: [Position] = (0..<81).map { Position(index: $0)! }

  /// 1-based, like "r1c1" for the top-left cell, as a player would say it.
  public var description: String { "r\(row + 1)c\(column + 1)" }
}
