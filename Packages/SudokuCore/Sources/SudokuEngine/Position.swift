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

  /// The 20 other cells that share this cell's row, column or box.
  ///
  /// A digit placed here can't appear in any of them.
  public var peers: [Position] { Self.peerTable[index] }

  /// Whether `other` shares a row, column or box with this cell (a cell is not its own peer).
  public func isPeer(of other: Position) -> Bool {
    guard other != self else { return false }

    return other.row == row || other.column == column || other.box == box
  }

  /// The nine rows, each listed left to right.
  public static let rows: [[Position]] = (0..<9).map { row in
    (0..<9).map { Position(row: row, column: $0)! }
  }

  /// The nine columns, each listed top to bottom.
  public static let columns: [[Position]] = (0..<9).map { column in
    (0..<9).map { Position(row: $0, column: column)! }
  }

  /// The nine 3×3 boxes, numbered like ``box``, each in row-major order.
  public static let boxes: [[Position]] = (0..<9).map { box in
    all.filter { $0.box == box }
  }

  /// All 27 units (rows, columns and boxes): each must hold every digit exactly once.
  public static let units: [[Position]] = rows + columns + boxes

  /// Peers of every position, by index, computed once.
  private static let peerTable: [[Position]] = all.map { position in
    all.filter { position.isPeer(of: $0) }
  }

  /// 1-based, like "r1c1" for the top-left cell, as a player would say it.
  public var description: String { "r\(row + 1)c\(column + 1)" }

  /// Parses a cell written like ``description``: `r3c5`, row then column, both 1-based.
  public init?(playerNotation text: String) {
    let text = text.lowercased()

    guard text.count == 4, text.first == "r", text.dropFirst(2).first == "c",
      let row = text.dropFirst(1).first?.wholeNumberValue,
      let column = text.dropFirst(3).first?.wholeNumberValue
    else { return nil }

    self.init(row: row - 1, column: column - 1)
  }
}
