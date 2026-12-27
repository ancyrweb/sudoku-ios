/// A 9×9 grid where each cell holds a digit or is empty.
public struct Grid: Hashable, Codable, Sendable {
    private var cells: [Digit?]

    /// An empty grid.
    public init() {
        cells = Array(repeating: nil, count: 81)
    }

    /// Parses 81 cells in row-major order. Digits 1–9 fill a cell; `0` or `.` leave it
    /// empty. Whitespace and newlines are ignored, so a grid can be written one row per line.
    /// Returns `nil` for any other character or a count other than 81.
    public init?(_ text: String) {
        var cells: [Digit?] = []
        for character in text where !character.isWhitespace {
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

    public subscript(position: Position) -> Digit? {
        get { cells[position.index] }
        set { cells[position.index] = newValue }
    }

    /// Number of cells holding a digit.
    public var filledCount: Int {
        cells.lazy.compactMap { $0 }.count
    }
}

extension Grid: CustomStringConvertible {
    /// One line per row, `.` for empty cells.
    public var description: String {
        (0..<9).map { row in
            String((0..<9).map { column in
                cells[row * 9 + column].map { Character($0.description) } ?? "."
            })
        }.joined(separator: "\n")
    }
}
