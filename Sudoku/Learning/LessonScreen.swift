import SudokuEngine
import SudokuGame
import SwiftUI

/// A lesson, one step at a time: pages to read and, for the lessons that have practice,
/// a board that shows the technique, then boards where the player applies it.
///
/// The lesson's content and the judging of answers come from ``LessonSession``; this
/// screen only shows the current step and passes on what the player does.
struct LessonScreen: View {
  /// Called once, with the session, when the player completes the lesson.
  let onComplete: (LessonSession) -> Void

  /// Goes back to the learning page.
  let onDone: () -> Void

  @State private var lesson: LessonSession

  /// The cell the player picked, in an exercise that doesn't point at one.
  @State private var focus: Position?

  /// What the lesson said about the last answer to the current exercise.
  @State private var feedback: Feedback?

  init(
    lesson: LessonSession,
    onComplete: @escaping (LessonSession) -> Void,
    onDone: @escaping () -> Void
  ) {
    self.onComplete = onComplete
    self.onDone = onDone
    _lesson = State(initialValue: lesson)
  }

  var body: some View {
    GeometryReader { proxy in
      let isLandscape = proxy.size.width > proxy.size.height
      let layout =
        isLandscape
        ? AnyLayout(HStackLayout(spacing: 40))
        : AnyLayout(VStackLayout(spacing: 32))

      VStack(spacing: 24) {
        header

        switch lesson.current {
        case .reading(let page):
          reading(page)

        case .example(let example):
          layout {
            board(example.board, focus: example.single.position)
            panel(isLandscape: isLandscape) { Text(example.text) }
          }

        case .exercise(let exercise):
          layout {
            board(exercise.board, focus: lesson.solved?.position ?? exercise.target ?? focus)
            panel(isLandscape: isLandscape) {
              Text(exercise.instruction)

              if let feedback { FeedbackLabel(feedback: feedback) }

              if lesson.solved == nil {
                NumberPad(
                  arrangement: isLandscape ? .block : .row,
                  isTakingNotes: .constant(false),
                  showsEditingKeys: false,
                  onDigit: { answer($0, at: exercise.target ?? focus) },
                  onErase: {}
                )
                .disabled(exercise.target == nil && focus == nil)
              }
            }
          }

        case nil:
          completion
        }
      }
      .padding(32)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }

  private var header: some View {
    HStack(spacing: 16) {
      Button(action: onDone) {
        Label("Lessons", systemImage: "chevron.left")
          .labelStyle(.iconOnly)
          .font(.title3)
      }

      Text(lesson.lesson.title)
        .font(.title.weight(.semibold))

      Spacer()

      ProgressView(value: Double(lesson.completedSteps), total: Double(lesson.steps.count))
        .frame(width: 160)
        .accessibilityLabel("Progress in the lesson")

      Text("\(min(lesson.completedSteps + 1, lesson.steps.count)) of \(lesson.steps.count)")
        .font(.title3)
        .monospacedDigit()
        .foregroundStyle(.secondary)
    }
  }

  private func reading(_ page: Page) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 28) {
        PageView(page: page)

        nextButton
      }
      .frame(maxWidth: 640)
      .frame(maxWidth: .infinity)
      .padding(.vertical, 16)
    }
    .scrollIndicators(.hidden)
    .id(lesson.completedSteps)  // each page starts from its top
  }

  /// The board of a step, with `lesson.solved` shown as a digit the player placed.
  private func board(_ grid: SudokuEngine.Grid, focus: Position?) -> some View {
    var game = Game(puzzle: grid, difficulty: .easy)

    if let solved = lesson.solved {
      // An empty cell of an unsolved board: the game can't refuse it.
      try? game.place(solved.digit, at: solved.position)
    }

    return BoardView(game: game, focus: focus, onSelect: select)
  }

  /// The words and controls that go with a board: beside it in landscape, under it in
  /// portrait.
  private func panel(
    isLandscape: Bool, @ViewBuilder content: () -> some View
  ) -> some View {
    VStack(alignment: .leading, spacing: 20) {
      content()

      if lesson.canAdvance { nextButton }
    }
    .font(.title3)
    .frame(maxWidth: isLandscape ? 300 : .infinity, alignment: .leading)
  }

  private var nextButton: some View {
    Button(action: advance) {
      Text(lesson.completedSteps + 1 == lesson.steps.count ? "Finish" : "Next")
        .font(.title3.weight(.semibold))
        .frame(maxWidth: .infinity, minHeight: 48)
    }
    .buttonStyle(.borderedProminent)
  }

  private var completion: some View {
    VStack(spacing: 20) {
      Image(systemName: "checkmark.seal.fill")
        .font(.system(size: 72))
        .foregroundStyle(.green)

      Text("Lesson complete")
        .font(.largeTitle.weight(.bold))

      Text(conclusion)
        .font(.title3)
        .foregroundStyle(.secondary)

      Button(action: onDone) {
        Text("Done")
          .font(.title3.weight(.semibold))
          .frame(maxWidth: 240, minHeight: 48)
      }
      .buttonStyle(.borderedProminent)
      .padding(.top, 12)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  /// What the player did, once the lesson is complete.
  private var conclusion: String {
    guard lesson.lesson.practice != nil else {
      return "You have read \(lesson.lesson.title)."
    }

    return lesson.mistakes == 0
      ? "You solved every exercise without a mistake."
      : "You solved every exercise. Mistakes on the way: \(lesson.mistakes)."
  }

  /// Focuses a cell, where the exercise leaves the choice to the player.
  private func select(_ position: Position) {
    guard case .exercise(let exercise) = lesson.current, exercise.target == nil,
      lesson.solved == nil
    else { return }

    if position != focus { SoundPlayer.shared.play(.select) }

    focus = position
  }

  private func answer(_ digit: Digit, at position: Position?) {
    guard let position, let given = try? lesson.answer(digit, at: position) else { return }

    feedback = given
    SoundPlayer.shared.play(given.isCorrect ? .reveal : .erase)
  }

  private func advance() {
    guard (try? lesson.advance()) != nil else { return }

    focus = nil
    feedback = nil

    if lesson.isComplete { onComplete(lesson) }
  }
}

/// What the lesson said about an answer, marked as right or wrong.
private struct FeedbackLabel: View {
  let feedback: Feedback

  var body: some View {
    Label {
      Text(feedback.explanation)
    } icon: {
      Image(systemName: feedback.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
        .foregroundStyle(feedback.isCorrect ? .green : .red)
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      (feedback.isCorrect ? Color.green : Color.red).opacity(0.12),
      in: RoundedRectangle(cornerRadius: 12))
  }
}

#Preview {
  var rng = SystemRandomNumberGenerator()

  LessonScreen(
    lesson: Lesson.nakedSingle.start(using: &rng), onComplete: { _ in }, onDone: {})
}
