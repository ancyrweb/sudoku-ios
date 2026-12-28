import SudokuEngine

/// What there is to learn about one solving technique: the words that explain it.
///
/// The words live here, not in a front end, so every front end teaches the same thing.
/// ``start(practice:using:)`` turns a lesson into something to go through.
public struct Lesson: Hashable, Sendable, Identifiable {
  /// A name for the lesson that never changes, like "naked-single": what the player's
  /// progress is filed under.
  public let id: String

  /// The technique the lesson teaches.
  public let technique: Technique

  /// The lesson's name, like "Naked Single".
  public let title: String

  /// The technique in one sentence.
  public let summary: String

  /// The explanation, one paragraph per element.
  public let explanation: [String]

  /// The lessons that exist, from the simplest technique on.
  public static let all = [nakedSingle]

  /// The first technique to learn: a cell with one candidate left.
  public static let nakedSingle = Lesson(
    id: "naked-single",
    technique: .nakedSingle,
    title: "Naked Single",
    summary: "A cell that can only hold one digit.",
    explanation: [
      """
      An empty cell can only hold a digit that isn't already in its row, its column or \
      its box. The digits it can still hold are its candidates.
      """,
      """
      When eight different digits are already taken around a cell, a single candidate is \
      left, and it must go there. That cell is a naked single: once you count what the \
      cell sees, nothing hides the answer.
      """,
      """
      To find one, pick an empty cell in a crowded part of the grid and count from 1 to \
      9, crossing off every digit in its row, column and box. If only one digit \
      survives, place it.
      """,
      """
      In this lesson, cells are named by their row and column, counted from the top \
      left: r3c5 is the cell in row 3, column 5.
      """,
    ]
  )

  /// Starts the lesson: the explanation, a worked example, an exercise on a cell that is
  /// pointed out, then `practice` exercises where the player finds the cell.
  ///
  /// The boards are drawn with `rng`: pass a ``SeededGenerator`` to get the same ones
  /// every time.
  public func start(
    practice: Int = 3,
    using rng: inout some RandomNumberGenerator
  ) -> LessonSession {
    var steps: [LessonStep] = [.explanation(explanation)]

    let example = PracticeBoard.withNakedSingle(givens: 26, using: &rng)
    steps.append(.example(Example(board: example.board, single: example.single)))

    let guided = PracticeBoard.withNakedSingle(givens: 26, using: &rng)
    steps.append(.exercise(Exercise(board: guided.board, target: guided.single.position)))

    for _ in 0..<max(0, practice) {
      let free = PracticeBoard.withNakedSingle(givens: 32, using: &rng)
      steps.append(.exercise(Exercise(board: free.board, target: nil)))
    }

    return LessonSession(lesson: self, steps: steps)
  }
}

/// One thing to read or to do in a lesson.
public enum LessonStep: Hashable, Sendable {
  /// Paragraphs to read.
  case explanation([String])

  /// The technique shown on a board.
  case example(Example)

  /// The player's turn.
  case exercise(Exercise)
}

/// A board on which the technique is pointed out and explained.
public struct Example: Hashable, Sendable {
  /// The board to look at.
  public let board: Grid

  /// The naked single to look at on it.
  public let single: NakedSingle

  /// What the example shows, in words.
  public var text: String {
    "Look at \(single.position). \(single.reasoning) So \(single.digit) goes there."
  }
}

extension NakedSingle {
  /// Why the cell can only hold its digit.
  ///
  /// Reads like "r3c5 sees 1 4 7 in its row, 2 9 in its column and 3 8 in its box: only
  /// 6 is left."
  public var reasoning: String {
    let sightings = [(rowDigits, "row"), (columnDigits, "column"), (boxDigits, "box")]
      .filter { $0.0.isEmpty == false }
      .map { digits, unit in "\(digits.map(\.description).joined(separator: " ")) in its \(unit)" }

    return "\(position) sees \(Wording.list(sightings, lastSeparator: "and")): "
      + "only \(digit) is left."
  }
}

/// How lists are written in the lessons' sentences.
enum Wording {
  /// `items` as "a", "a and b" or "a, b and c", with `lastSeparator` for "and".
  static func list(_ items: [String], lastSeparator: String) -> String {
    guard let last = items.last, items.count > 1 else { return items.first ?? "" }

    return items.dropLast().joined(separator: ", ") + " \(lastSeparator) \(last)"
  }
}

/// Draws the boards that lessons use.
enum PracticeBoard {
  /// A board of `givens` digits (at least eight) where one cell is a naked single.
  ///
  /// The digits come from one valid solution, so the board has no conflict. The eight
  /// digits that single out the cell are spread over its row, column and box, as they
  /// would be in a game; the rest is picked at random. Other cells may be naked singles
  /// too.
  static func withNakedSingle(
    givens: Int,
    using rng: inout some RandomNumberGenerator
  ) -> (board: Grid, single: NakedSingle) {
    let solution = Solver.randomSolution(using: &rng)
    let target = Position.all.randomElement(using: &rng)!
    var kept: [Position] = []

    // One peer for each of the eight other digits: every digit is in the cell's row.
    for digit in Digit.all where digit != solution[target] {
      let holders = target.peers.filter { solution[$0] == digit }
      kept.append(holders.randomElement(using: &rng)!)
    }

    let others = Position.all.filter { $0 != target && kept.contains($0) == false }
    kept += others.shuffled(using: &rng).prefix(max(0, givens - kept.count))

    var board = Grid()
    for position in kept { board[position] = solution[position] }

    return (board, NakedSingle(at: target, in: board)!)
  }
}
