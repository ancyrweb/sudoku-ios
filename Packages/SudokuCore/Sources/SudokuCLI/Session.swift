import SudokuEngine
import SudokuGame

/// A game played from the terminal: the game itself plus the CLI's own state (the focus).
///
/// Kept free of I/O so it can be tested: `main.swift` reads lines and prints what this
/// returns.
struct Session {
  /// The game being played.
  private(set) var game: Game

  /// The focused cell.
  ///
  /// UI state, so it lives here and not in ``Game``.
  private(set) var focus: Position?

  init(game: Game) {
    self.game = game
  }

  /// Applies `command` and returns a message for the player, if there is one to show.
  ///
  /// ``Command/quit`` is handled by the caller.
  mutating func handle(_ command: Command) -> String? {
    switch command {
    case .focus(let position):
      focus = position
      return nil

    case .place(let digit, let position):
      return edit(at: position) { game, target throws(MoveError) in
        try game.place(digit, at: target)
      }

    case .clear(let position):
      return edit(at: position) { game, target throws(MoveError) in
        try game.clear(at: target)
      }

    case .help:
      return Self.help

    case .quit:
      return nil
    }
  }

  /// Runs `move` on `position`, or on the focused cell when `position` is `nil`.
  ///
  /// Naming a cell also focuses it.
  private mutating func edit(
    at position: Position?,
    _ move: (inout Game, Position) throws(MoveError) -> Void
  ) -> String? {
    guard let target = position ?? focus else {
      return "Pick a cell first, like \"r3c5 7\"."
    }

    focus = target

    do throws(MoveError) {
      try move(&game, target)
      return nil
    } catch {
      switch error {
      case .cellIsGiven: return "\(target) is part of the puzzle and can't be changed."
      case .gameIsOver: return "The puzzle is solved: the game is over."
      }
    }
  }

  /// How to play, shown at start and on `help`.
  static let help = """
    Commands:
      r3c5      focus row 3, column 5
      r3c5 7    place 7 in r3c5
      7         place 7 in the focused cell
      r3c5 x    clear r3c5 (also 0 or .)
      x         clear the focused cell
      help      show this help
      quit      leave the game
    Your digits are shown in [brackets]. Arrows mark the focused cell's row and column.
    """
}
