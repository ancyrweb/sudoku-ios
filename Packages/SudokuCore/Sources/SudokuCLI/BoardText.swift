import SudokuEngine
import SudokuGame

/// Draws the board as plain text, readable without colours.
///
/// Givens are bare (` 5 `), the player's digits are in brackets (`[5]`), and empty cells
/// show a dot (` · `). The focused cell's row and column are marked with arrows, and
/// the focused cell itself with `>5<`.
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
      line += cellText(game.cell(at: position), isFocused: position == focus)

      if column % 3 == 2 { line += "|" }
    }

    return line
  }

  private static func cellText(_ cell: Cell, isFocused: Bool) -> String {
    let symbol = cell.digit?.description ?? "·"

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
    case .empty: return "\(focus): empty"
    case .given(let digit): return "\(focus): \(digit), part of the puzzle"
    case .entry(let digit): return "\(focus): \(digit), yours"
    }
  }
}
