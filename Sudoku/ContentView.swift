import SudokuGame
import SudokuStorage
import SwiftUI

/// The root view: owns the current game, keeps it saved, prepares new puzzles, and
/// moves between the home screen and the game.
struct ContentView: View {
  /// The current game: the one being played, or the saved one waiting on the home screen.
  @State private var game: Game?

  /// Whether the player is in the game rather than on the home screen.
  @State private var isPlaying = false
  @State private var isPreparing = false

  private let saved = SavedGames(store: FileGameStore.applicationSupport())

  var body: some View {
    Group {
      if isPlaying, let game = Binding($game) {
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
          onNewGame: startNewGame
        )
        .transition(.opacity)
      }
    }
    .animation(.easeInOut(duration: 0.25), value: isPlaying)
    .task {
      // The saved game, if any: the home screen offers to continue it.
      if game == nil { game = saved.load() }
    }
    .onChange(of: game) { _, game in
      // After every change, so nothing is lost even if the system closes the app.
      if let game { try? saved.save(game) }
    }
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
