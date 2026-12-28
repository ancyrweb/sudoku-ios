import SudokuEngine

/// One lesson of the ``Handbook``: pages to read about a technique or an idea, sometimes
/// followed by practice on a board.
///
/// The words live here, not in a front end, so every front end teaches the same thing.
/// ``start(practice:using:)`` turns a lesson into something to go through.
public struct Lesson: Hashable, Codable, Sendable, Identifiable {
  /// The exercises a lesson can end with.
  public enum Practice: String, Hashable, Codable, Sendable {
    /// Placing the digit of a naked single: a worked example, then exercises.
    case nakedSingle
  }

  /// A name for the lesson that never changes, like "naked-single": what the player's
  /// progress is filed under.
  public let id: String

  /// The lesson's name, like "Naked pair".
  public let title: String

  /// The lesson in one sentence; empty for the few that have none.
  public let summary: String

  /// What there is to read, one page at a time.
  public let pages: [Page]

  /// The practice that follows the reading, if the lesson has some.
  public let practice: Practice?

  /// A lesson made of `pages`, followed by `practice` if there is some.
  public init(id: String, title: String, summary: String, pages: [Page], practice: Practice?) {
    self.id = id
    self.title = title
    self.summary = summary
    self.pages = pages
    self.practice = practice
  }

  /// Every lesson of the handbook, in reading order.
  public static let all = Handbook.shared.lessons

  /// The lesson on naked singles, the first to come with practice on a board.
  public static let nakedSingle = all.first { $0.id == "naked-single" }!

  /// Starts the lesson: its pages, then its practice if it has some.
  ///
  /// For naked singles the practice is a worked example, an exercise on a cell that is
  /// pointed out, then `practice` exercises where the player finds the cell. The boards
  /// are drawn with `rng`: pass a ``SeededGenerator`` to get the same ones every time.
  public func start(
    practice count: Int = 3,
    using rng: inout some RandomNumberGenerator
  ) -> LessonSession {
    var steps = pages.map(LessonStep.reading)

    if practice == .nakedSingle {
      let example = PracticeBoard.withNakedSingle(givens: 26, using: &rng)
      steps.append(.example(Example(board: example.board, single: example.single)))

      let guided = PracticeBoard.withNakedSingle(givens: 26, using: &rng)
      steps.append(.exercise(Exercise(board: guided.board, target: guided.single.position)))

      for _ in 0..<max(0, count) {
        let free = PracticeBoard.withNakedSingle(givens: 32, using: &rng)
        steps.append(.exercise(Exercise(board: free.board, target: nil)))
      }
    }

    return LessonSession(lesson: self, steps: steps)
  }
}

/// One thing to read or to do in a lesson.
public enum LessonStep: Hashable, Sendable {
  /// A page to read.
  case reading(Page)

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
