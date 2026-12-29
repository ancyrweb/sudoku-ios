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
        ? AnyLayout(HStackLayout(spacing: Theme.Space.huge))
        : AnyLayout(VStackLayout(spacing: Theme.Space.xxxl))

      VStack(spacing: Theme.Space.xxl) {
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
      .padding(Theme.Space.xxxl)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }

  private var header: some View {
    HStack(spacing: Theme.Space.lg) {
      Button(action: onDone) {
        Label("Lessons", systemImage: "chevron.left")
          .labelStyle(.iconOnly)
          .font(Theme.Font.body)
      }

      Text(lesson.lesson.title)
        .font(Theme.Font.screenTitle)

      Spacer()

      ProgressView(value: Double(lesson.completedSteps), total: Double(lesson.steps.count))
        .frame(width: 160)
        .accessibilityLabel("Progress in the lesson")

      Text("\(min(lesson.completedSteps + 1, lesson.steps.count)) of \(lesson.steps.count)")
        .font(Theme.Font.body)
        .monospacedDigit()
        .foregroundStyle(Theme.Palette.textMuted)
    }
  }

  private func reading(_ page: Page) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Theme.Space.xxxl) {
        PageView(page: page)

        nextButton
      }
      .frame(maxWidth: Theme.Size.readingWidth)
      .frame(maxWidth: .infinity)
      .padding(.vertical, Theme.Space.lg)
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
    VStack(alignment: .leading, spacing: Theme.Space.xl) {
      content()

      if lesson.canAdvance { nextButton }
    }
    .font(Theme.Font.body)
    .frame(maxWidth: isLandscape ? 300 : .infinity, alignment: .leading)
  }

  private var nextButton: some View {
    Button(action: advance) {
      Text(lesson.completedSteps + 1 == lesson.steps.count ? "Finish" : "Next")
        .font(Theme.Font.action)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.buttonHeight)
    }
    .buttonStyle(.borderedProminent)
  }

  private var completion: some View {
    VStack(spacing: Theme.Space.xl) {
      Image(systemName: "checkmark.seal.fill")
        .font(Theme.Font.hero)
        .foregroundStyle(Theme.Palette.success)

      Text("Lesson complete")
        .font(Theme.Font.display)

      Text(conclusion)
        .font(Theme.Font.body)
        .foregroundStyle(Theme.Palette.textMuted)

      Button(action: onDone) {
        Text("Done")
          .font(Theme.Font.action)
          .frame(maxWidth: Theme.Size.buttonWidth, minHeight: Theme.Size.buttonHeight)
      }
      .buttonStyle(.borderedProminent)
      .padding(.top, Theme.Space.md)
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

  /// The colour that says whether the answer is right.
  private var tone: Color {
    feedback.isCorrect ? Theme.Palette.success : Theme.Palette.danger
  }

  var body: some View {
    Label {
      Text(feedback.explanation)
    } icon: {
      Image(systemName: feedback.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
        .foregroundStyle(tone)
    }
    .padding(Theme.Space.lg)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      Theme.Palette.wash(tone), in: RoundedRectangle(cornerRadius: Theme.Radius.panel))
  }
}

#Preview {
  var rng = SystemRandomNumberGenerator()

  LessonScreen(
    lesson: Lesson.nakedSingle.start(using: &rng), onComplete: { _ in }, onDone: {})
}
