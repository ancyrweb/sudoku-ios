import SudokuEngine

/// A lesson being followed: its steps, where the player is, and how they are doing.
///
/// Like ``Game``, a value type with no knowledge of any interface. Front ends show
/// ``current``, send answers with ``answer(_:at:)`` and move on with ``advance()``.
public struct LessonSession: Hashable, Sendable {
  /// The lesson being followed.
  public let lesson: Lesson

  /// Everything there is to read and do, in order.
  public let steps: [LessonStep]

  /// How many steps are behind the player.
  public private(set) var completedSteps = 0

  /// The right answer the player gave to the current exercise, once they have.
  ///
  /// A solved exercise stays in front of the player until they move on, so they can read
  /// why the answer is right.
  public private(set) var solved: NakedSingle?

  /// How many wrong answers the player has given so far.
  public private(set) var mistakes = 0

  init(lesson: Lesson, steps: [LessonStep]) {
    self.lesson = lesson
    self.steps = steps
  }

  /// The step in front of the player, or `nil` once the lesson is complete.
  public var current: LessonStep? {
    completedSteps < steps.count ? steps[completedSteps] : nil
  }

  /// Whether every step is done.
  public var isComplete: Bool { current == nil }

  /// Whether the player can move on: there is a step, and it isn't an unsolved exercise.
  public var canAdvance: Bool {
    switch current {
    case .explanation, .example: true
    case .exercise: solved != nil
    case nil: false
    }
  }

  /// Moves on to the next step.
  ///
  /// - Throws: ``LessonError/exerciseNotSolved`` while the current exercise waits for
  ///   the right answer, or ``LessonError/lessonIsOver`` once the lesson is complete.
  ///   The session is unchanged.
  public mutating func advance() throws(LessonError) {
    guard isComplete == false else { throw .lessonIsOver }
    guard canAdvance else { throw .exerciseNotSolved }

    completedSteps += 1
    solved = nil
  }

  /// Answers the current exercise by placing `digit` at `position`.
  ///
  /// A right answer solves the exercise; a wrong one counts as a mistake, and the player
  /// can try again.
  /// - Throws: ``LessonError/nothingToAnswer`` if the current step isn't an exercise
  ///   waiting for an answer, or ``LessonError/lessonIsOver`` once the lesson is
  ///   complete. The session is unchanged.
  @discardableResult
  public mutating func answer(_ digit: Digit, at position: Position) throws(LessonError)
    -> Feedback
  {
    guard let current else { throw .lessonIsOver }
    guard case .exercise(let exercise) = current, solved == nil else { throw .nothingToAnswer }

    let feedback = exercise.check(digit, at: position)

    if case .correct(let single) = feedback {
      solved = single
    } else {
      mistakes += 1
    }

    return feedback
  }
}

/// Why a lesson refused what the player asked.
public enum LessonError: Error, Hashable, Sendable {
  /// The current exercise must be solved before moving on.
  case exerciseNotSolved

  /// There is no exercise waiting for an answer: the step is for reading, or the
  /// exercise is already solved.
  case nothingToAnswer

  /// The lesson is complete.
  case lessonIsOver
}
