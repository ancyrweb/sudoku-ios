import SudokuEngine
import SudokuGame

/// Draws the board as plain text, readable without colours.
///
/// Givens are bare (` 5 `), the player's digits are in brackets (`[5]`), empty cells
/// show a dot (` · `), and empty cells with notes show ` ∴ `. The focused cell's row and
/// column are marked with arrows, and the focused cell itself with `>5<`. Other cells
/// holding the focused cell's digit show as `*5*` (given) or `{5}` (the player's), and
/// cells in conflict as `!5!`, which wins over the other marks but the focus.
enum BoardText {
  static func render(_ game: Game, focus: Position?) -> String {
    "    \(game.difficulty.name) · \(clock(game.elapsed))\n" + renderGrid(game, focus: focus)
  }

  /// The board alone, without the line that gives the level and the time.
  static func renderGrid(_ game: Game, focus: Position?) -> String {
    var lines: [String] = []

    lines.append(columnHeader(focus: focus))
    lines.append(separator)

    for row in 0..<9 {
      lines.append(rowLine(row, of: game, focus: focus))

      if row % 3 == 2 { lines.append(separator) }
    }

    return lines.joined(separator: "\n")
  }

  /// The time spent, like `7:05`, or `1:07:05` from an hour on.
  static func clock(_ elapsed: Duration) -> String {
    let total = Int(elapsed.components.seconds)
    let (hours, minutes, seconds) = (total / 3600, total / 60 % 60, total % 60)
    let padded = { (value: Int) in value < 10 ? "0\(value)" : "\(value)" }

    return hours > 0
      ? "\(hours):\(padded(minutes)):\(padded(seconds))"
      : "\(minutes):\(padded(seconds))"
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
    let highlights = game.highlights(focus: focus)
    var line = " \(marker)\(row + 1) |"

    for column in 0..<9 {
      let position = Position(row: row, column: column)!
      line += cellText(game, at: position, highlights: highlights)

      if column % 3 == 2 { line += "|" }
    }

    return line
  }

  private static func cellText(
    _ game: Game, at position: Position, highlights: Highlights
  ) -> String {
    let cell = game.cell(at: position)
    let hasNotes = game.notes(at: position).isEmpty == false
    let symbol = cell.digit?.description ?? (hasNotes ? "∴" : "·")
    let isSameDigit = highlights.holdsDigit(position)

    if position == highlights.focus { return ">\(symbol)<" }
    if game.conflicts.contains(position) { return "!\(symbol)!" }

    switch cell {
    case .entry: return isSameDigit ? "{\(symbol)}" : "[\(symbol)]"
    case .given: return isSameDigit ? "*\(symbol)*" : " \(symbol) "
    case .empty: return " \(symbol) "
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
    case .given(let digit): return "\(focus): \(digit), part of the puzzle" + clash(game, focus)
    case .entry(let digit): return "\(focus): \(digit), yours" + clash(game, focus)
    }
  }

  private static func clash(_ game: Game, _ position: Position) -> String {
    game.conflicts.contains(position) ? ", repeated in its row, column or box" : ""
  }

  /// The board with every cell drawn as 3×3 characters, to read all the notes at once.
  ///
  /// A note shows as its digit in its own spot (1 top-left … 9 bottom-right), or as `*`
  /// when it's the focused cell's digit. A given shows as its digit in the middle, the
  /// player's digits as `[5]`.
  static func renderNotes(_ game: Game, focus: Position? = nil) -> String {
    let highlights = game.highlights(focus: focus)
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
          line += noteBand(band, of: game, at: position, highlights: highlights)
          line += column % 3 == 2 ? "|" : " "
        }

        lines.append(line)
      }

      lines.append(row % 3 == 2 ? separator : "|" + String(repeating: " ", count: 35) + "|")
    }

    return lines.joined(separator: "\n")
  }

  /// How one note spot reads: `.` when unnoted, `*` for the focused digit, else the digit.
  private static func noteMark(
    _ digit: Digit, isNoted: Bool, highlights: Highlights
  ) -> Character {
    if isNoted == false { return "." }
    if highlights.emphasizes(note: digit) { return "*" }

    return Character(digit.description)
  }

  /// One of the three lines of a cell in ``renderNotes(_:focus:)``.
  private static func noteBand(
    _ band: Int, of game: Game, at position: Position, highlights: Highlights
  ) -> String {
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
          return noteMark(digit, isNoted: notes.contains(digit), highlights: highlights)
        })
    }
  }
}
