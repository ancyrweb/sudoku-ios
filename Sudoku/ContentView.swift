import SudokuGame
import SudokuStorage
import SwiftUI

/// The root view: owns the current game, keeps it saved, and prepares new puzzles.
struct ContentView: View {
  @State private var game: Game?
  @State private var isPreparing = false

  private let saved = SavedGames(store: FileGameStore.applicationSupport())

  var body: some View {
    Group {
      if let game = Binding($game) {
        GameScreen(game: game, isPreparing: isPreparing, onNewGame: startNewGame)
      } else {
        ProgressView("Preparing a puzzle…")
      }
    }
    .task {
      // The saved game, or a new Easy one the very first time.
      if game == nil { game = await saved.resume() }
    }
    .onChange(of: game) { _, game in
      // After every change, so nothing is lost even if the system closes the app.
      if let game { try? saved.save(game) }
    }
  }

  /// Replaces the current game with a new one at `difficulty`.
  ///
  /// The puzzle is generated off the main thread, so the screen stays responsive.
  private func startNewGame(_ difficulty: Difficulty) {
    isPreparing = true

    Task {
      game = await Game.generate(difficulty)
      isPreparing = false
    }
  }
}

#Preview {
  ContentView()
}
