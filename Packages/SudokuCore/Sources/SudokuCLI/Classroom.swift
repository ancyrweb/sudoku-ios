import SudokuEngine
import SudokuGame

/// A lesson followed from the terminal: what to print for each step, and what the
/// player's lines mean.
///
/// Like ``Session``, kept free of I/O so it can be tested: `main.swift` reads lines and
/// prints what this returns.
struct Classroom {
  /// The lesson being followed.
  private(set) var lesson: LessonSession

  /// What the player has learnt so far, this lesson included once it is complete.
  ///
  /// The caller saves it.
  private(set) var progress: LearningProgress

  init(lesson: LessonSession, progress: LearningProgress) {
    self.lesson = lesson
    self.progress = progress
  }

  /// Whether the lesson is complete, so there is nothing left to ask.
  var isOver: Bool { lesson.isComplete }

  /// What the player sees now: where they are in the lesson, then the step itself.
  var screen: String {
    guard let step = lesson.current else {
      let mistakes = lesson.mistakes == 1 ? "1 mistake" : "\(lesson.mistakes) mistakes"
      let score = lesson.lesson.practice == nil ? "" : ", with \(mistakes)"

      return "Lesson complete: \(lesson.lesson.title)\(score). Well done.\n"
        + "Lessons learnt: \(progress.learntLessons.count) of \(Lesson.all.count)"
    }

    let title =
      "\(lesson.lesson.title) · step \(lesson.completedSteps + 1) of \(lesson.steps.count)"

    switch step {
    case .reading(let page):
      return ([title] + page.blocks.map(Self.text) + [Self.pressEnter])
        .joined(separator: "\n\n")

    case .example(let example):
      let board = Self.board(example.board, focus: example.single.position)

      return [title, board, example.text, Self.pressEnter].joined(separator: "\n\n")

    case .exercise(let exercise):
      let board = Self.board(exercise.board, focus: exercise.target, placing: lesson.solved)
      let ask = lesson.solved == nil ? exercise.instruction : Self.pressEnter

      return [title, board, ask].joined(separator: "\n\n")
    }
  }

  /// Applies one line typed by the player and returns what to tell them, if anything.
  ///
  /// An empty line (or `next`) moves on; `r3c5 7` answers an exercise, and a digit alone
  /// answers one that points at a cell. Quitting is handled by the caller.
  mutating func handle(_ line: String) -> String? {
    if line.allSatisfy(\.isWhitespace) || Self.isNext(line) { return advance() }

    switch Command(parsing: line) {
    case .place(let digit, let position):
      return answer(digit, at: position)

    case .help:
      return Self.help

    default:
      return "Didn't get that. Type \"help\" for what you can do in a lesson."
    }
  }

  private static func isNext(_ line: String) -> Bool {
    line.lowercased().split(whereSeparator: \.isWhitespace) == ["next"]
  }

  private mutating func advance() -> String? {
    do throws(LessonError) {
      try lesson.advance()
      progress.record(lesson)  // only once the lesson is complete

      return nil
    } catch {
      return Self.explain(error)
    }
  }

  private mutating func answer(_ digit: Digit, at position: Position?) -> String {
    guard case .exercise(let exercise) = lesson.current else {
      return Self.explain(isOver ? .lessonIsOver : .nothingToAnswer)
    }

    guard let target = position ?? exercise.target else {
      return "Name the cell too, like \"r3c5 7\"."
    }

    do throws(LessonError) {
      return try lesson.answer(digit, at: target).explanation
    } catch {
      return Self.explain(error)
    }
  }

  private static func explain(_ error: LessonError) -> String {
    switch error {
    case .exerciseNotSolved: "Solve the exercise first: place a digit, like \"r3c5 7\"."
    case .nothingToAnswer: "There is nothing to answer here. Press Enter to go on."
    case .lessonIsOver: "The lesson is complete."
    }
  }

  /// A lesson's board, drawn like a game's, with `single` shown as placed by the player.
  private static func board(
    _ grid: Grid, focus: Position?, placing single: NakedSingle? = nil
  ) -> String {
    var game = Game(puzzle: grid, difficulty: .easy)

    if let single {
      // An empty cell of an unsolved board: the game can't refuse it.
      try? game.place(single.digit, at: single.position)
    }

    return BoardText.renderGrid(game, focus: single?.position ?? focus)
  }

  /// A block of a page as plain text, for a terminal.
  static func text(_ block: Block) -> String {
    switch block {
    case .paragraph(let text):
      return Block.plain(text)

    case .code(let code):
      return code.split(separator: "\n", omittingEmptySubsequences: false)
        .map { "    \($0)" }
        .joined(separator: "\n")

    case .list(let items, let ordered):
      return items.enumerated()
        .map { index, item in "  \(ordered ? "\(index + 1)." : "-") \(Block.plain(item))" }
        .joined(separator: "\n")

    case .table(let rows):
      return rows.map { row in "  " + row.map(Block.plain).joined(separator: " | ") }
        .joined(separator: "\n")
    }
  }

  /// The lessons there are, chapter by chapter, with a mark on those the player has
  /// learnt and the name to type to follow each.
  static func catalog(_ progress: LearningProgress) -> String {
    var lines = ["Lessons learnt: \(progress.learntLessons.count) of \(Lesson.all.count)"]

    for chapter in Handbook.shared.chapters {
      lines.append("")
      lines.append(chapter.title)

      for lesson in chapter.lessons {
        let mark = progress.hasLearnt(lesson) ? "x" : " "

        lines.append("  [\(mark)] \(lesson.id): \(lesson.title). \(progress.status(of: lesson)).")
      }
    }

    lines.append("")
    lines.append("Follow a lesson with: sudoku learn <name>, like \"sudoku learn naked-single\".")

    return lines.joined(separator: "\n")
  }

  private static let pressEnter = "Press Enter to go on."

  /// What the player can type in a lesson, shown at start and on `help`.
  static let help = """
    In a lesson:
      (Enter)   go on to the next step (also "next")
      r3c5 7    answer an exercise: 7 goes in row 3, column 5
      7         the same, when the exercise points at a cell
      help      show this help
      quit      leave the lesson
    """
}
