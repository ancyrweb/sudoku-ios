/// A 9×9 grid where each cell holds a digit or is empty.
public struct Grid: Hashable, Codable, Sendable {
  private var cells: [Digit?]

  /// An empty grid.
  public init() {
    cells = Array(repeating: nil, count: 81)
  }

  /// Parses 81 cells in row-major order.
  ///
  /// Digits 1–9 fill a cell; `0` or `.` leave it empty. Whitespace and newlines are
  /// ignored, so a grid can be written one row per line.
  /// Returns `nil` for any other character or a count other than 81.
  public init?(_ text: String) {
    var cells: [Digit?] = []

    for character in text where character.isWhitespace == false {
      switch character {
      case ".", "0":
        cells.append(nil)
      default:
        guard let value = character.wholeNumberValue, let digit = Digit(value) else { return nil }

        cells.append(digit)
      }
    }

    guard cells.count == 81 else { return nil }

    self.cells = cells
  }

  /// The digit at `position`, or `nil` if the cell is empty.
  public subscript(position: Position) -> Digit? {
    get { cells[position.index] }
    set { cells[position.index] = newValue }
  }

  /// Number of cells holding a digit.
  public var filledCount: Int {
    cells.lazy.compactMap { $0 }.count
  }

  /// Whether the grid is a finished Sudoku.
  ///
  /// True when every cell holds a digit and no row, column or box holds a digit twice.
  public var isSolved: Bool {
    guard filledCount == 81 else { return false }

    return Position.units.allSatisfy { unit in
      Set(unit.compactMap { self[$0] }).count == 9
    }
  }

  /// The cells whose digit appears more than once in one of their units.
  ///
  /// Every cell involved is included, not just one of each pair. Judged by the rules
  /// alone, never against a solution: an empty set doesn't mean the digits are right.
  public var conflicts: Set<Position> {
    var conflicts = Set<Position>()

    for unit in Position.units {
      let byDigit = Dictionary(grouping: unit.filter { self[$0] != nil }) { self[$0]! }

      for cells in byDigit.values where cells.count > 1 {
        conflicts.formUnion(cells)
      }
    }

    return conflicts
  }
}

extension Grid: CustomStringConvertible {
  /// One line per row, `.` for empty cells.
  public var description: String {
    (0..<9).map { row in
      String(
        (0..<9).map { column in
          cells[row * 9 + column].map { Character($0.description) } ?? "."
        })
    }.joined(separator: "\n")
  }
}

extension Grid {
  /// The 81 cells on one line, `.` for empty cells, like `53..7....6..195...`.
  public var compactDescription: String {
    String(cells.map { $0.map { Character($0.description) } ?? "." })
  }

  /// Encoded as its ``compactDescription``: short, and readable in a saved file.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(compactDescription)
  }

  /// Decodes a grid written as text, rejecting anything ``init(_:)`` rejects.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    let text = try container.decode(String.self)

    guard let grid = Grid(text) else {
      throw DecodingError.dataCorruptedError(
        in: container, debugDescription: "Not a grid of 81 cells: \(text)")
    }

    self = grid
  }
}
