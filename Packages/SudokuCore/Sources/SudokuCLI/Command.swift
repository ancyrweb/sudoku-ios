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

  /// `r3c5 n4` or `n125`: add each digit to the cell's notes, or remove it if present.
  case toggleNotes(DigitSet, at: Position?)

  /// `hint`: reveal the right digit in a cell picked at random.
  case hint

  /// `solve`: reveal every remaining digit.
  case solve

  /// `notes`: show the board with every cell's notes.
  case showNotes

  /// `new hard`, or `new` for the current level: start a new game.
  case newGame(Difficulty?)

  /// `yes`/`y` or `no`/`n`: answer the question asked before replacing or solving a game.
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
    case "notes": .showNotes
    case "hint": .hint
    case "solve": .solve
    case "yes", "y": .confirm(true)
    case "no", "n": .confirm(false)
    default: nil
    }
  }

  private static func edit(_ word: String, at position: Position?) -> Command? {
    if ["x", "0", "."].contains(word) { return .clear(at: position) }

    if word.first == "n", word.count > 1 {
      let digits = word.dropFirst().map { character in
        character.wholeNumberValue.flatMap { Digit($0) }
      }

      guard digits.allSatisfy({ $0 != nil }) else { return nil }

      return .toggleNotes(DigitSet(digits.compactMap { $0 }), at: position)
    }

    guard let value = Int(word), let digit = Digit(value) else { return nil }

    return .place(digit, at: position)
  }
}
