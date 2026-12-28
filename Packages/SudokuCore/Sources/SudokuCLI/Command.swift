import SudokuEngine
import SudokuGame

/// What the player typed, once understood.
///
/// Cells are written like `r3c5` (row 3, column 5, both 1-based). A command without a
/// cell applies to the focused cell.
enum Command: Equatable {
  /// `r3c5`: focus a cell.
  case focus(Position)

  /// `r3c5 7` or `7`: place a digit.
  case place(Digit, at: Position?)

  /// `r3c5 x` or `x` (also `0` or `.`): clear a cell.
  case clear(at: Position?)

  /// `new hard`, or `new` for the current level: start a new game.
  case newGame(Difficulty?)

  /// `yes`/`y` or `no`/`n`: answer the question asked before replacing a game.
  case confirm(Bool)

  /// `help`, `h` or `?`.
  case help

  /// `quit`, `q` or `exit`.
  case quit

  /// Parses one line of input.
  ///
  /// Returns `nil` if it isn't a command.
  init?(parsing line: String) {
    let words = line.lowercased().split(whereSeparator: \.isWhitespace).map(String.init)

    switch words.count {
    case 1:
      if let command = Self.keyword(words[0]) {
        self = command
      } else if let position = Position(playerNotation: words[0]) {
        self = .focus(position)
      } else if let command = Self.edit(words[0], at: nil) {
        self = command
      } else {
        return nil
      }

    case 2 where words[0] == "new":
      guard let difficulty = Difficulty(rawValue: words[1]) else { return nil }

      self = .newGame(difficulty)

    case 2:
      guard let position = Position(playerNotation: words[0]),
        let command = Self.edit(words[1], at: position)
      else { return nil }

      self = command

    default:
      return nil
    }
  }

  private static func keyword(_ word: String) -> Command? {
    switch word {
    case "help", "h", "?": .help
    case "quit", "q", "exit": .quit
    case "new": .newGame(nil)
    case "yes", "y": .confirm(true)
    case "no", "n": .confirm(false)
    default: nil
    }
  }

  private static func edit(_ word: String, at position: Position?) -> Command? {
    if ["x", "0", "."].contains(word) { return .clear(at: position) }

    guard let value = Int(word), let digit = Digit(value) else { return nil }

    return .place(digit, at: position)
  }
}

extension Position {
  /// Parses a cell written like `r3c5`: row then column, both 1-based.
  init?(playerNotation text: String) {
    let text = text.lowercased()

    guard text.count == 4, text.first == "r", text.dropFirst(2).first == "c",
      let row = text.dropFirst(1).first?.wholeNumberValue,
      let column = text.dropFirst(3).first?.wholeNumberValue
    else { return nil }

    self.init(row: row - 1, column: column - 1)
  }
}
