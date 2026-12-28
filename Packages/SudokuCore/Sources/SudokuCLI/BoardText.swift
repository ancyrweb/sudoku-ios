import SudokuEngine
import SudokuGame

/// Draws the board as plain text, readable without colours.
///
/// Givens are bare (` 5 `), the player's digits are in brackets (`[5]`), empty cells
/// show a dot (` · `), and empty cells with notes show ` ∴ `. The focused cell's row and
/// column are marked with arrows, and the focused cell itself with `>5<`.
enum BoardText {
  static func render(_ game: Game, focus: Position?) -> String {
    var lines: [String] = []

    lines.append("    \(game.difficulty.name)")
    lines.append(columnHeader(focus: focus))
    lines.append(separator)

    for row in 0..<9 {
      lines.append(rowLine(row, of: game, focus: focus))

      if row % 3 == 2 { lines.append(separator) }
    }

    return lines.joined(separator: "\n")
  }

  private static let separator = "    +---------+---------+---------+"

  private static func columnHeader(focus: Position?) -> String {
    var header = "     "

    for column in 0..<9 {
      let isFocused = focus?.column == column
      header += isFocused ? "v\(column + 1) " : " \(column + 1) "

      if column % 3 == 2 { header += " " }
    }

    return header
  }

  private static func rowLine(_ row: Int, of game: Game, focus: Position?) -> String {
    let marker = focus?.row == row ? ">" : " "
    var line = " \(marker)\(row + 1) |"

    for column in 0..<9 {
      let position = Position(row: row, column: column)!
      line += cellText(game, at: position, isFocused: position == focus)

      if column % 3 == 2 { line += "|" }
    }

    return line
  }

  private static func cellText(_ game: Game, at position: Position, isFocused: Bool) -> String {
    let cell = game.cell(at: position)
    let hasNotes = game.notes(at: position).isEmpty == false
    let symbol = cell.digit?.description ?? (hasNotes ? "∴" : "·")

    if isFocused { return ">\(symbol)<" }

    switch cell {
    case .entry: return "[\(symbol)]"
    case .given, .empty: return " \(symbol) "
    }
  }

  /// One line about the focused cell, since its brackets give way to the focus marks.
  static func status(_ game: Game, focus: Position?) -> String? {
    guard let focus else { return nil }

    switch game.cell(at: focus) {
    case .empty:
      let notes = game.notes(at: focus)

      return notes.isEmpty
        ? "\(focus): empty"
        : "\(focus): empty, notes \(notes.map(\.description).joined(separator: " "))"
    case .given(let digit): return "\(focus): \(digit), part of the puzzle"
    case .entry(let digit): return "\(focus): \(digit), yours"
    }
  }

  /// The board with every cell drawn as 3×3 characters, to read all the notes at once.
  ///
  /// A note shows as its digit in its own spot (1 top-left … 9 bottom-right). A given
  /// shows as its digit in the middle, the player's digits as `[5]`.
  static func renderNotes(_ game: Game) -> String {
    let separator =
      "+"
      + Array(repeating: String(repeating: "-", count: 11), count: 3)
      .joined(separator: "+") + "+"
    var lines = [separator]

    for row in 0..<9 {
      for band in 0..<3 {
        var line = "|"

        for column in 0..<9 {
          let position = Position(row: row, column: column)!
          line += noteBand(band, of: game, at: position)
          line += column % 3 == 2 ? "|" : " "
        }

        lines.append(line)
      }

      lines.append(row % 3 == 2 ? separator : "|" + String(repeating: " ", count: 35) + "|")
    }

    return lines.joined(separator: "\n")
  }

  /// One of the three lines of a cell in ``renderNotes(_:)``.
  private static func noteBand(_ band: Int, of game: Game, at position: Position) -> String {
    switch game.cell(at: position) {
    case .given(let digit):
      return band == 1 ? " \(digit) " : "   "

    case .entry(let digit):
      return band == 1 ? "[\(digit)]" : "   "

    case .empty:
      let notes = game.notes(at: position)

      return String(
        (1...3).map { offset in
          let digit = Digit(band * 3 + offset)!
          return notes.contains(digit) ? Character(digit.description) : "."
        })
    }
  }
}
