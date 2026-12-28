import SudokuEngine
import SudokuGame

/// A game played from the terminal: the game itself plus the CLI's own state (the focus
/// and a pending question).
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

  /// What waits for the player's answer, because it would end the current game.
  enum Pending: Equatable {
    /// Replacing the game with a new one at this level.
    case newGame(Difficulty)
    /// Revealing the solution.
    case solve
  }

  /// The action waiting for the player to confirm, if any.
  private(set) var pending: Pending?

  /// Makes the puzzle for a new game.
  ///
  /// Injected so tests can use a seeded generator.
  private let makeGame: (Difficulty) -> Game

  /// Picks the cells that hints reveal.
  ///
  /// Injected so tests can use a seeded generator.
  private var rng: any RandomNumberGenerator

  init(
    game: Game,
    rng: any RandomNumberGenerator,
    makeGame: @escaping (Difficulty) -> Game
  ) {
    self.game = game
    self.rng = rng
    self.makeGame = makeGame
  }

  /// Counts `time` as spent on the game: what the player took to type a line.
  mutating func spend(_ time: Duration) {
    game.spend(time)
  }

  /// Applies `command` and returns a message for the player, if there is one to show.
  ///
  /// ``Command/quit`` is handled by the caller. While an action waits for confirmation,
  /// any command other than an answer backs out of it, then runs as usual.
  mutating func handle(_ command: Command) -> String? {
    if case .confirm(let answer) = command { return confirm(answer) }

    pending = nil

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

    case .toggleNotes(let digits, let position):
      // All or nothing: one refused digit leaves the other notes as they were.
      return edit(at: position) { game, target throws(MoveError) in
        var noted = game
        for digit in digits { try noted.toggleNote(digit, at: target) }

        game = noted
      }

    case .hint:
      return hint()

    case .solve:
      return solve()

    case .showNotes:
      return BoardText.renderNotes(game, focus: focus)

    case .newGame(let difficulty):
      return newGame(difficulty ?? game.difficulty)

    case .help:
      return Self.help

    case .confirm, .quit:
      return nil
    }
  }

  /// Starts a new game at `difficulty`, or asks first if that would lose progress.
  private mutating func newGame(_ difficulty: Difficulty) -> String {
    guard game.isInProgress == false else {
      pending = .newGame(difficulty)
      return "Your current puzzle will be lost. Start a new \(difficulty.name) game? (yes/no)"
    }

    return start(difficulty)
  }

  private mutating func confirm(_ answer: Bool) -> String {
    guard let action = pending else { return "There is nothing to confirm." }

    pending = nil

    guard answer else { return "Keeping the current game." }

    switch action {
    case .newGame(let difficulty): return start(difficulty)
    case .solve: return revealSolution()
    }
  }

  private mutating func start(_ difficulty: Difficulty) -> String {
    game = makeGame(difficulty)
    focus = nil

    return "New \(difficulty.name) game."
  }

  /// Reveals a digit and focuses its cell, so the board shows where it went.
  private mutating func hint() -> String {
    do throws(MoveError) {
      let position = try game.revealHint(using: &rng)
      focus = position

      return "Hint: \(position) is \(game.board[position]!)."
    } catch {
      return Self.explain(error, at: focus)
    }
  }

  /// Asks before revealing the solution, every time: it ends the game.
  ///
  /// A solved game has nothing to ask about, so it gets the usual refusal.
  private mutating func solve() -> String {
    guard game.isSolved == false else { return Self.explain(.gameIsOver, at: focus) }

    pending = .solve

    return "The game will finish the puzzle for you. Reveal the solution? (yes/no)"
  }

  /// Reveals digits until the puzzle is solved, all at once: a terminal has no use for
  /// the pace an app gives it.
  private mutating func revealSolution() -> String {
    var revealed = 0

    do throws(MoveError) {
      repeat {
        try game.revealHint(using: &rng)
        revealed += 1
      } while game.isSolved == false

      focus = nil

      return "Revealed the last \(revealed) digits."
    } catch {
      return Self.explain(error, at: focus)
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
      return Self.explain(error, at: target)
    }
  }

  /// Why the game refused a move, in the player's words.
  private static func explain(_ error: MoveError, at target: Position?) -> String {
    let cell = target?.description ?? "That cell"

    switch error {
    case .cellIsGiven: return "\(cell) is part of the puzzle and can't be changed."
    case .gameIsOver: return "The puzzle is solved: the game is over. Type \"new\" to play again."
    case .cellHasDigit: return "\(cell) holds a digit: clear it to change its notes."
    case .puzzleHasNoSolution: return "This puzzle has no solution, so there is no hint to give."
    case .noteIsRuledOut(let digit, let holders):
      let cells = holders.map(\.description).joined(separator: ", ")

      return "\(digit) can't be noted in \(cell): it is already in \(cells)."
    }
  }

  /// How to play, shown at start and on `help`.
  static let help = """
    Commands:
      r3c5      focus row 3, column 5
      r3c5 7    place 7 in r3c5
      7         place 7 in the focused cell
      r3c5 x    clear r3c5 (also 0 or .)
      x         clear the focused cell (a cell without a digit loses its notes)
      r3c5 n4   add or remove 4 in r3c5's notes (n125 toggles several)
      n4        the same, in the focused cell
      notes     show the board with every cell's notes
      hint      reveal the right digit in a cell picked at random
      solve     reveal every remaining digit
      new hard  start a new game: easy, medium or hard ("new" keeps the level)
      help      show this help
      quit      leave the game
    The time you've spent on the puzzle is shown above the board, next to the level.
    Your digits are shown in [brackets], cells with notes as ∴. Arrows mark the focused
    cell's row and column; other cells with its digit show as *5* or {5} (and as * in
    the notes board). Digits repeated in a row, column or box show as !5!.
    """
}
