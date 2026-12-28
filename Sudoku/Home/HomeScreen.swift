import SudokuGame
import SwiftUI

/// The first screen: welcomes the player, who continues the saved game, starts a new one
/// or follows a lesson, and can read about the game.
struct HomeScreen: View {
  /// The game to continue, if one was saved.
  let saved: Game?

  /// Whether a new puzzle is being generated.
  let isPreparing: Bool

  /// Goes back to the saved game.
  let onContinue: () -> Void

  /// Starts a new game at the given level, without asking: this screen asks first.
  let onNewGame: (Difficulty) -> Void

  /// Opens a lesson.
  let onLearn: (Lesson) -> Void

  /// The level of a new game waiting for the player to confirm losing the saved one.
  @State private var pendingNewGame: Difficulty?

  @State private var isShowingAbout = false

  var body: some View {
    VStack(spacing: 40) {
      VStack(spacing: 16) {
        Logo()

        Text(unfinished == nil ? "Welcome to Neuf" : "Welcome back")
          .font(.largeTitle.weight(.bold))

        Text("Nine digits, one solution.")
          .font(.title3)
          .foregroundStyle(.secondary)
      }

      VStack(spacing: 28) {
        if let unfinished {
          continueButton(unfinished)
        }

        newGame
        lessons
      }
      .disabled(isPreparing)
      .overlay {
        if isPreparing {
          ProgressView("Preparing a puzzle…")
            .padding(24)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
      }
    }
    .frame(maxWidth: 440)
    .padding(32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .overlay(alignment: .bottom) {
      Button("About Neuf") { isShowingAbout = true }
        .font(.subheadline)
        .padding(24)
    }
    .sheet(isPresented: $isShowingAbout) { AboutView() }
    .alert(
      "Start a new \(pendingNewGame?.name ?? "") game?",
      isPresented: Binding(
        get: { pendingNewGame != nil },
        set: { if $0 == false { pendingNewGame = nil } }
      ),
      presenting: pendingNewGame
    ) { difficulty in
      Button("Start New Game", role: .destructive) { onNewGame(difficulty) }
      Button("Keep My Game", role: .cancel) {}
    } message: { _ in
      Text("Your current puzzle will be lost.")
    }
  }

  /// The saved game, if there is still something to play in it.
  private var unfinished: Game? {
    guard let saved, saved.isSolved == false else { return nil }

    return saved
  }

  private func continueButton(_ game: Game) -> some View {
    Button(action: onContinue) {
      VStack(spacing: 4) {
        Text("Continue")
          .font(.title2.weight(.semibold))

        Text("\(game.difficulty.name) · \(game.elapsed.formatted(game.elapsed.clockFormat))")
          .font(.subheadline)
          .monospacedDigit()
          .opacity(0.85)
      }
      .frame(maxWidth: .infinity, minHeight: 64)
    }
    .buttonStyle(.borderedProminent)
  }

  private var newGame: some View {
    VStack(spacing: 12) {
      Text("New Game")
        .font(.headline)
        .foregroundStyle(.secondary)

      HStack(spacing: 12) {
        ForEach(Difficulty.allCases, id: \.self) { difficulty in
          Button {
            requestNewGame(difficulty)
          } label: {
            Text(difficulty.name)
              .font(.title3.weight(.medium))
              .frame(maxWidth: .infinity, minHeight: 56)
          }
          .buttonStyle(.bordered)
        }
      }
    }
  }

  private var lessons: some View {
    VStack(spacing: 12) {
      Text("Learn")
        .font(.headline)
        .foregroundStyle(.secondary)

      ForEach(Lesson.all, id: \.technique) { lesson in
        Button {
          onLearn(lesson)
        } label: {
          HStack(spacing: 12) {
            Image(systemName: "graduationcap")
              .font(.title2)

            VStack(alignment: .leading, spacing: 2) {
              Text(lesson.title)
                .font(.title3.weight(.medium))

              Text(lesson.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Spacer()
          }
          .padding(.horizontal, 8)
          .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.bordered)
      }
    }
  }

  /// Starts a new game, or asks first if the saved one would lose progress.
  private func requestNewGame(_ difficulty: Difficulty) {
    if saved?.isInProgress == true {
      pendingNewGame = difficulty
    } else {
      onNewGame(difficulty)
    }
  }
}

#Preview("First launch") {
  HomeScreen(
    saved: nil, isPreparing: false, onContinue: {}, onNewGame: { _ in }, onLearn: { _ in })
}

#Preview("Coming back") {
  HomeScreen(
    saved: .sample, isPreparing: false, onContinue: {}, onNewGame: { _ in }, onLearn: { _ in })
}
