import SudokuEngine

/// A board on which the player applies the technique: they place the digit of a naked
/// single.
public struct Exercise: Hashable, Sendable {
  /// The board to work on.
  public let board: Grid

  /// The cell the player is told to look at, or `nil` if finding it is the exercise.
  public let target: Position?

  /// What the player is asked to do.
  public var instruction: String {
    if let target {
      "Look at \(target). Count the digits in its row, column and box: which one is left?"
    } else {
      "Find a cell with a single candidate left, and place its digit."
    }
  }

  /// The answers that are right: the pointed cell's naked single, or any on the board.
  public var solutions: [NakedSingle] {
    NakedSingle.all(in: board).filter { target == nil || $0.position == target }
  }

  /// Judges placing `digit` at `position`, and says why it is right or wrong.
  ///
  /// The board isn't changed: an exercise is a question, not a game.
  public func check(_ digit: Digit, at position: Position) -> Feedback {
    if let target, position != target { return .lookElsewhere(target: target) }

    if let held = board[position] { return .cellIsFilled(position, holding: held) }

    guard let single = NakedSingle(at: position, in: board) else {
      return .notASingle(position, candidates: board.candidates(at: position))
    }

    guard digit == single.digit else {
      // The digit isn't the candidate, so a peer holds it.
      let holder = position.peers.first { board[$0] == digit }!

      return .wrongDigit(digit, at: position, heldBy: holder)
    }

    return .correct(single)
  }
}

/// What the lesson answers when the player tries something in an exercise.
public enum Feedback: Hashable, Sendable {
  /// The right digit in a naked single.
  case correct(NakedSingle)

  /// The exercise points at `target`, and the player answered elsewhere.
  case lookElsewhere(target: Position)

  /// The cell already holds a digit.
  case cellIsFilled(Position, holding: Digit)

  /// The cell is empty but still has several candidates.
  case notASingle(Position, candidates: DigitSet)

  /// The cell is a naked single, but not for this digit: a peer already holds it.
  case wrongDigit(Digit, at: Position, heldBy: Position)

  /// Whether the answer was right.
  public var isCorrect: Bool {
    if case .correct = self { true } else { false }
  }

  /// The feedback in words: what was right, or what to look at again.
  public var explanation: String {
    switch self {
    case .correct(let single):
      return "Right! \(single.reasoning)"

    case .lookElsewhere(let target):
      return "This exercise is about \(target). Look at that cell."

    case .cellIsFilled(let position, let digit):
      return "\(position) already holds a \(digit). Look for an empty cell."

    case .notASingle(let position, let candidates):
      let choices = Wording.list(candidates.map(\.description), lastSeparator: "or")

      return "\(position) can still hold \(choices), so it isn't a naked single. "
        + "Look for a cell with only one candidate."

    case .wrongDigit(let digit, let position, let holder):
      let unit =
        holder.row == position.row ? "row" : holder.column == position.column ? "column" : "box"

      return "\(digit) can't go in \(position): its \(unit) already has one, at \(holder). "
        + "Count again."
    }
  }
}
