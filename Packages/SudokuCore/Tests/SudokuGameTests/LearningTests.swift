import Foundation
import SudokuEngine
import Testing

@testable import SudokuGame

private func cell(_ name: String) -> Position { Position(playerNotation: name)! }

private func digits(_ values: Int...) -> DigitSet { DigitSet(values.map { Digit($0)! }) }

/// r1c1 is empty and sees 2 3 4 in its row, 5 6 7 in its column and 8 9 in its box.
private let corner = Grid(
  """
  .234.....
  .8.......
  ..9......
  5........
  6........
  7........
  .........
  .........
  .........
  """)!

/// The sample's puzzle, where r5c5 can only be 5 and r1c3 can be 1, 2 or 4.
private let sample = Game.sample.puzzle

private let words = Page(blocks: [.paragraph("Words.")])

/// A lesson with two pages and the naked single's practice.
private let withPractice = Lesson(
  id: "with-practice", title: "With practice", summary: "", pages: [words, words],
  practice: .nakedSingle)

/// A lesson that is only read.
private let readingOnly = Lesson(
  id: "reading-only", title: "Reading only", summary: "", pages: [words, words, words],
  practice: nil)

struct HandbookTests {
  @Test func shipsChaptersOfLessons() {
    let handbook = Handbook.shared

    #expect(handbook.chapters.count >= 14)
    #expect(handbook.lessons.count >= 70)
    #expect(handbook.lessons == Lesson.all)
    #expect(handbook.chapters.allSatisfy { $0.lessons.isEmpty == false })
    #expect(handbook.chapters.map(\.title).contains("Singles"))
  }

  @Test func everyChapterAndLessonHasANameThatIsItsOwn() {
    let handbook = Handbook.shared

    #expect(Set(handbook.chapters.map(\.id)).count == handbook.chapters.count)
    #expect(Set(Lesson.all.map(\.id)).count == Lesson.all.count)
    #expect(Lesson.all.allSatisfy { $0.id.isEmpty == false && $0.title.isEmpty == false })
  }

  @Test func everyLessonHasSomethingToRead() {
    for lesson in Lesson.all {
      #expect(lesson.pages.isEmpty == false, "\(lesson.id)")
      #expect(lesson.pages.allSatisfy { $0.blocks.isEmpty == false }, "\(lesson.id)")

      for block in lesson.pages.flatMap(\.blocks) {
        switch block {
        case .paragraph(let text), .code(let text):
          #expect(text.isEmpty == false, "\(lesson.id)")
        case .list(let items, _):
          #expect(
            items.isEmpty == false && items.allSatisfy { $0.isEmpty == false }, "\(lesson.id)")
        case .table(let rows):
          #expect(rows.count > 1 && Set(rows.map(\.count)).count == 1, "\(lesson.id)")
        }
      }
    }
  }

  @Test func theNakedSingleComesWithPractice() {
    #expect(Lesson.nakedSingle.id == "naked-single")
    #expect(Lesson.nakedSingle.practice == .nakedSingle)
    #expect(Lesson.nakedSingle.title.hasPrefix("Naked single"))
    #expect(Lesson.nakedSingle.summary == "If a cell has one remaining candidate, place it.")
    #expect(Lesson.all.filter { $0.practice != nil } == [.nakedSingle])
  }

  @Test func readsAHandbookFromJSON() throws {
    let json = """
      {"chapters": [{"id": "c", "title": "Chapter", "lessons": [
        {"id": "l", "title": "Lesson", "summary": "S.", "practice": "nakedSingle", "pages": [
          {"blocks": [
            {"paragraph": {"_0": "Text"}}, {"code": {"_0": "a b"}},
            {"list": {"_0": ["one", "two"], "ordered": true}},
            {"table": {"_0": [["h"], ["v"]]}}
          ]}
        ]},
        {"id": "m", "title": "Other", "summary": "", "pages": []}
      ]}]}
      """

    let handbook = try #require(Handbook.decode(Data(json.utf8)))

    #expect(handbook.chapters.map(\.title) == ["Chapter"])
    #expect(handbook.lessons.map(\.id) == ["l", "m"])
    #expect(handbook.lessons[0].practice == .nakedSingle)
    #expect(handbook.lessons[1].practice == nil)
    #expect(
      handbook.lessons[0].pages == [
        Page(blocks: [
          .paragraph("Text"), .code("a b"), .list(["one", "two"], ordered: true),
          .table([["h"], ["v"]]),
        ])
      ])
  }

  @Test func refusesWhatIsNotAHandbook() {
    #expect(Handbook.decode(Data("not json".utf8)) == nil)
    #expect(Handbook.decode(Data(#"{"chapters": [{"id": "c"}]}"#.utf8)) == nil)
  }

  @Test func removesInlineMarks() {
    #expect(Block.plain("**Rule:** place *it* in `r1c1`.") == "Rule: place it in r1c1.")
    #expect(Block.plain("Nothing to remove.") == "Nothing to remove.")
  }
}

struct LessonTests {
  @Test func aLessonWithoutPracticeIsItsPages() {
    var rng = SeededGenerator(seed: 1)

    let session = readingOnly.start(using: &rng)

    #expect(session.steps == [.reading(words), .reading(words), .reading(words)])
    #expect(session.lesson == readingOnly)
  }

  @Test func practiceFollowsTheReading() throws {
    var rng = SeededGenerator(seed: 1)

    let session = withPractice.start(practice: 2, using: &rng)

    #expect(session.steps.count == 6)
    #expect(session.steps[0] == .reading(words))
    #expect(session.steps[1] == .reading(words))

    guard case .example(let example) = session.steps[2] else {
      Issue.record("An example should follow the reading")
      return
    }
    #expect(NakedSingle(at: example.single.position, in: example.board) == example.single)

    guard case .exercise(let guided) = session.steps[3] else {
      Issue.record("An exercise should follow the example")
      return
    }
    let target = try #require(guided.target)
    #expect(guided.solutions.map(\.position) == [target])

    for step in session.steps[4...] {
      guard case .exercise(let free) = step else {
        Issue.record("The last steps should be exercises")
        return
      }
      #expect(free.target == nil)
      #expect(free.solutions.isEmpty == false)
    }
  }

  @Test func practiceDefaultsToThreeAndIsNeverNegative() {
    var rng = SeededGenerator(seed: 1)

    #expect(withPractice.start(using: &rng).steps.count == 7)
    #expect(withPractice.start(practice: -1, using: &rng).steps.count == 4)
  }

  @Test func theSameSeedGivesTheSameLesson() {
    var first = SeededGenerator(seed: 42)
    var second = SeededGenerator(seed: 42)

    #expect(Lesson.nakedSingle.start(using: &first) == Lesson.nakedSingle.start(using: &second))
  }
}

struct PracticeBoardTests {
  @Test(arguments: 1...20)
  func isAValidBoardWithANakedSingle(seed: UInt64) {
    var rng = SeededGenerator(seed: seed)

    let (board, single) = PracticeBoard.withNakedSingle(givens: 30, using: &rng)

    #expect(board.filledCount == 30)
    #expect(board.conflicts.isEmpty)
    #expect(Solver.solve(board) != nil)
    #expect(board[single.position] == nil)
    #expect(board.candidates(at: single.position) == [single.digit])
  }

  @Test func keepsAtLeastTheEightDigitsThatSingleOutTheCell() {
    var rng = SeededGenerator(seed: 3)

    let (board, single) = PracticeBoard.withNakedSingle(givens: 0, using: &rng)

    #expect(board.filledCount == 8)
    #expect(NakedSingle(at: single.position, in: board) == single)
  }
}

struct WordingTests {
  @Test func writesListsTheWayPeopleDo() {
    #expect(Wording.list([], lastSeparator: "and") == "")
    #expect(Wording.list(["a"], lastSeparator: "and") == "a")
    #expect(Wording.list(["a", "b"], lastSeparator: "and") == "a and b")
    #expect(Wording.list(["a", "b", "c"], lastSeparator: "or") == "a, b or c")
  }

  @Test func saysWhyACellIsANakedSingle() throws {
    let three = try #require(NakedSingle(at: cell("r1c1"), in: corner))
    let two = try #require(NakedSingle(at: cell("r5c5"), in: sample))

    #expect(
      three.reasoning
        == "r1c1 sees 2 3 4 in its row, 5 6 7 in its column and 8 9 in its box: only 1 is left.")
    #expect(
      two.reasoning == "r5c5 sees 1 3 4 8 in its row and 2 6 7 9 in its column: only 5 is left.")
  }

  @Test func anExampleTellsWhereToLookAndWhatGoesThere() throws {
    let single = try #require(NakedSingle(at: cell("r1c1"), in: corner))

    let text = Example(board: corner, single: single).text

    #expect(text.hasPrefix("Look at r1c1. r1c1 sees 2 3 4 in its row"))
    #expect(text.hasSuffix("only 1 is left. So 1 goes there."))
  }
}

struct ExerciseTests {
  let guided = Exercise(board: sample, target: cell("r5c5"))
  let free = Exercise(board: sample, target: nil)
  let five = Digit(5)!

  @Test func asksForTheCellOrPointsAtIt() {
    #expect(guided.instruction.hasPrefix("Look at r5c5."))
    #expect(free.instruction == "Find a cell with a single candidate left, and place its digit.")
  }

  @Test func theRightDigitInANakedSingleIsCorrect() throws {
    let single = try #require(NakedSingle(at: cell("r5c5"), in: sample))

    #expect(guided.check(five, at: cell("r5c5")) == .correct(single))
    #expect(free.check(five, at: cell("r5c5")) == .correct(single))
    #expect(free.check(five, at: cell("r5c5")).isCorrect)
    #expect(free.check(five, at: cell("r5c5")).explanation == "Right! \(single.reasoning)")
  }

  @Test func aGuidedExerciseOnlyAcceptsItsCell() {
    let feedback = guided.check(five, at: cell("r1c3"))

    #expect(feedback == .lookElsewhere(target: cell("r5c5")))
    #expect(feedback.isCorrect == false)
    #expect(feedback.explanation == "This exercise is about r5c5. Look at that cell.")
  }

  @Test func aFreeExerciseAcceptsAnyNakedSingle() {
    #expect(guided.solutions.map(\.position) == [cell("r5c5")])
    #expect(free.solutions == NakedSingle.all(in: sample))

    for single in free.solutions {
      #expect(free.check(single.digit, at: single.position).isCorrect)
    }
  }

  @Test func aFilledCellIsRefused() {
    let feedback = free.check(five, at: cell("r1c1"))

    #expect(feedback == .cellIsFilled(cell("r1c1"), holding: five))
    #expect(feedback.explanation == "r1c1 already holds a 5. Look for an empty cell.")
  }

  @Test func aCellWithSeveralCandidatesIsExplained() {
    let feedback = free.check(Digit(4)!, at: cell("r1c3"))

    #expect(feedback == .notASingle(cell("r1c3"), candidates: digits(1, 2, 4)))
    #expect(
      feedback.explanation
        == "r1c3 can still hold 1, 2 or 4, so it isn't a naked single. Look for a cell with only one candidate."
    )
  }

  @Test func aWrongDigitIsShownWhereItAlreadyIs() {
    let inRow = free.check(Digit(4)!, at: cell("r5c5"))
    let inColumn = free.check(Digit(7)!, at: cell("r5c5"))
    let inBox = Exercise(board: corner, target: nil).check(Digit(8)!, at: cell("r1c1"))

    #expect(inRow == .wrongDigit(Digit(4)!, at: cell("r5c5"), heldBy: cell("r5c1")))
    #expect(
      inRow.explanation == "4 can't go in r5c5: its row already has one, at r5c1. Count again.")
    #expect(
      inColumn.explanation
        == "7 can't go in r5c5: its column already has one, at r1c5. Count again.")
    #expect(
      inBox.explanation == "8 can't go in r1c1: its box already has one, at r2c2. Count again.")
  }
}

struct LessonSessionTests {
  /// A lesson with one of each kind of step, on boards known in advance.
  func session() throws -> LessonSession {
    let single = try #require(NakedSingle(at: cell("r1c1"), in: corner))

    return LessonSession(
      lesson: .nakedSingle,
      steps: [
        .reading(words),
        .example(Example(board: corner, single: single)),
        .exercise(Exercise(board: sample, target: nil)),
      ])
  }

  @Test func startsOnTheFirstStep() throws {
    let session = try session()

    #expect(session.current == .reading(words))
    #expect(session.completedSteps == 0)
    #expect(session.isComplete == false)
    #expect(session.canAdvance)
    #expect(session.mistakes == 0)
  }

  @Test func readingStepsHaveNothingToAnswer() throws {
    var session = try session()
    let before = session

    #expect(throws: LessonError.nothingToAnswer) {
      try session.answer(Digit(5)!, at: cell("r5c5"))
    }
    #expect(session == before)
  }

  @Test func anExerciseMustBeSolvedBeforeMovingOn() throws {
    var session = try session()
    try session.advance()
    try session.advance()

    #expect(session.canAdvance == false)
    #expect(throws: LessonError.exerciseNotSolved) { try session.advance() }
    #expect(session.completedSteps == 2)
  }

  @Test func aWrongAnswerCountsAsAMistakeAndCanBeRetried() throws {
    var session = try session()
    try session.advance()
    try session.advance()

    let wrong = try session.answer(Digit(4)!, at: cell("r5c5"))

    #expect(wrong.isCorrect == false)
    #expect(session.mistakes == 1)
    #expect(session.solved == nil)

    let right = try session.answer(Digit(5)!, at: cell("r5c5"))

    #expect(right.isCorrect)
    #expect(session.mistakes == 1)
    #expect(session.solved?.position == cell("r5c5"))
    #expect(session.canAdvance)
  }

  @Test func aSolvedExerciseTakesNoMoreAnswers() throws {
    var session = try session()
    try session.advance()
    try session.advance()
    try session.answer(Digit(5)!, at: cell("r5c5"))

    #expect(throws: LessonError.nothingToAnswer) {
      try session.answer(Digit(5)!, at: cell("r5c5"))
    }
  }

  @Test func endsAfterTheLastStep() throws {
    var session = try session()
    try session.advance()
    try session.advance()
    try session.answer(Digit(5)!, at: cell("r5c5"))

    try session.advance()

    #expect(session.isComplete)
    #expect(session.current == nil)
    #expect(session.solved == nil)
    #expect(session.canAdvance == false)
    #expect(throws: LessonError.lessonIsOver) { try session.advance() }
    #expect(throws: LessonError.lessonIsOver) { try session.answer(Digit(5)!, at: cell("r5c5")) }
  }
}

/// A complete session of the naked-single lesson, after `mistakes` wrong answers.
private func completed(mistakes: Int) throws -> LessonSession {
  var session = LessonSession(
    lesson: .nakedSingle, steps: [.exercise(Exercise(board: sample, target: nil))])

  for _ in 0..<mistakes { try session.answer(Digit(4)!, at: cell("r5c5")) }

  try session.answer(Digit(5)!, at: cell("r5c5"))
  try session.advance()

  return session
}

struct LearningProgressTests {
  @Test func nothingIsLearntAtFirst() {
    let progress = LearningProgress()

    #expect(progress.hasLearnt(.nakedSingle) == false)
    #expect(progress.record(for: .nakedSingle) == nil)
    #expect(progress.learntLessons.isEmpty)
  }

  @Test func aCompletedLessonIsLearnt() throws {
    var progress = LearningProgress()

    let recorded = progress.record(try completed(mistakes: 2))

    #expect(recorded)
    #expect(progress.hasLearnt(.nakedSingle))
    #expect(progress.learntLessons == [.nakedSingle])
    #expect(progress.record(for: .nakedSingle)?.completions == 1)
    #expect(progress.record(for: .nakedSingle)?.fewestMistakes == 2)
  }

  @Test func anUnfinishedLessonIsIgnored() {
    var progress = LearningProgress()
    var rng = SeededGenerator(seed: 1)

    let recorded = progress.record(Lesson.nakedSingle.start(using: &rng))

    #expect(recorded == false)
    #expect(progress == LearningProgress())
  }

  @Test func followingALessonAgainKeepsTheBestGo() throws {
    var progress = LearningProgress()
    progress.record(try completed(mistakes: 2))

    progress.record(try completed(mistakes: 0))
    progress.record(try completed(mistakes: 5))

    #expect(progress.record(for: .nakedSingle)?.completions == 3)
    #expect(progress.record(for: .nakedSingle)?.fewestMistakes == 0)
  }

  @Test(arguments: [
    (1, 0, "Completed once, with no mistakes"),
    (1, 1, "Completed once, with 1 mistake"),
    (1, 4, "Completed once, with 4 mistakes"),
    (3, 1, "Completed 3 times, at best with 1 mistake"),
  ])
  func saysTheRecordInWords(completions: Int, fewestMistakes: Int, summary: String) {
    let record = LearningProgress.Record(completions: completions, fewestMistakes: fewestMistakes)

    #expect(record.summary == summary)
  }

  @Test func saysWhereThePlayerStandsOnALesson() throws {
    var progress = LearningProgress()
    var rng = SeededGenerator(seed: 1)
    var read = readingOnly.start(using: &rng)
    for _ in read.steps { try read.advance() }

    #expect(progress.status(of: .nakedSingle) == "Not learnt yet")
    #expect(progress.status(of: readingOnly) == "Not learnt yet")

    progress.record(try completed(mistakes: 1))
    progress.record(read)

    #expect(progress.status(of: .nakedSingle) == "Completed once, with 1 mistake")
    #expect(progress.status(of: readingOnly) == "Read once")

    progress.record(read)

    #expect(progress.status(of: readingOnly) == "Read 2 times")
    #expect(progress.learntLessons == [.nakedSingle])  // only the handbook's lessons count
  }
}

struct SavedLearningTests {
  @Test func nothingSavedMeansNothingLearnt() {
    #expect(SavedLearning(store: MemoryStore()).load() == LearningProgress())
  }

  @Test func bringsBackWhatWasLearnt() throws {
    let saved = SavedLearning(store: MemoryStore())
    var progress = LearningProgress()
    progress.record(try completed(mistakes: 1))

    try saved.save(progress)

    #expect(saved.load() == progress)
    #expect(saved.load().record(for: .nakedSingle)?.fewestMistakes == 1)
  }

  @Test func filesTheRecordUnderTheLessonsName() throws {
    let store = MemoryStore()
    var progress = LearningProgress()
    progress.record(try completed(mistakes: 0))

    try SavedLearning(store: store).save(progress)
    let text = String(decoding: try #require(store.contents), as: UTF8.self)

    #expect(text.contains(#""naked-single""#))
    #expect(text.contains(#""version" : 1"#))
  }

  @Test(arguments: [
    "not json at all",
    #"{"version": 1}"#,
    #"{"version": 99, "progress": {"records": {}}}"#,
  ])
  func dropsASaveThatCantBeRead(contents: String) {
    let store = MemoryStore(Data(contents.utf8))

    #expect(SavedLearning(store: store).load() == LearningProgress())
    #expect(store.contents == nil)  // deleted, so it never gets in the way again
  }

  @Test func treatsAFailingStoreAsNothingLearnt() {
    let saved = SavedLearning(store: MemoryStore(Data("x".utf8), failsToRead: true))

    #expect(saved.load() == LearningProgress())
  }
}
