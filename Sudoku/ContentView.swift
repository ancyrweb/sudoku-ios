import SudokuGame
import SudokuStorage
import SwiftUI

/// The root view: owns the current game and the learning progress, keeps both saved,
/// prepares new puzzles, and moves between the home screen, the game and the lessons.
struct ContentView: View {
  /// The current game: the one being played, or the saved one waiting on the home screen.
  @State private var game: Game?

  /// Whether the player is in the game rather than on the home screen.
  @State private var isPlaying = false
  @State private var isPreparing = false

  /// Whether the player is on the learning page, or in a lesson opened from it.
  @State private var isLearning = false

  /// Which lessons the player has learnt.
  @State private var progress = LearningProgress()

  /// The lesson the player is following, if any.
  ///
  /// It isn't kept between launches.
  @State private var lesson: LessonSession?

  private let saved = SavedGames(store: FileGameStore.applicationSupport())
  private let savedLearning = SavedLearning(
    store: FileGameStore.applicationSupport(fileName: "learning.json"))

  var body: some View {
    Group {
      if let lesson {
        LessonScreen(lesson: lesson, onComplete: recordLesson, onDone: { self.lesson = nil })
          .transition(.opacity)
      } else if isLearning {
        LearnScreen(progress: progress, onHome: { isLearning = false }, onLearn: startLesson)
          .transition(.opacity)
      } else if isPlaying, let game = Binding($game) {
        GameScreen(
          game: game,
          isPreparing: isPreparing,
          onNewGame: startNewGame,
          onHome: { isPlaying = false }
        )
        .transition(.opacity)
      } else {
        HomeScreen(
          saved: game,
          isPreparing: isPreparing,
          onContinue: { isPlaying = true },
          onNewGame: startNewGame,
          learntCount: progress.learntLessons.count,
          onLearn: { isLearning = true }
        )
        .transition(.opacity)
      }
    }
    .animation(.easeInOut(duration: 0.25), value: isPlaying)
    .animation(.easeInOut(duration: 0.25), value: lesson == nil)
    .animation(.easeInOut(duration: 0.25), value: isLearning)
    .task {
      // The saved game, if any: the home screen offers to continue it.
      if game == nil { game = saved.load() }

      progress = savedLearning.load()
    }
    .onChange(of: game) { _, game in
      // After every change, so nothing is lost even if the system closes the app.
      if let game { try? saved.save(game) }
    }
  }

  /// Opens `lesson` on freshly drawn boards.
  private func startLesson(_ lesson: Lesson) {
    var rng = SystemRandomNumberGenerator()

    self.lesson = lesson.start(using: &rng)
  }

  /// Remembers that the player completed a lesson, right away so it is never lost.
  private func recordLesson(_ session: LessonSession) {
    progress.record(session)
    try? savedLearning.save(progress)
  }

  /// Replaces the current game with a new one at `difficulty`, and shows it.
  ///
  /// The puzzle is generated off the main thread, so the screen stays responsive.
  private func startNewGame(_ difficulty: Difficulty) {
    isPreparing = true

    Task {
      game = await Game.generate(difficulty)
      isPreparing = false
      isPlaying = true
    }
  }
}

#Preview {
  ContentView()
}
