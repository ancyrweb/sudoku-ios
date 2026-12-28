import SudokuGame
import SwiftUI

/// The root view: owns the current game and prepares new puzzles.
struct ContentView: View {
  @State private var game: Game?
  @State private var isPreparing = false

  var body: some View {
    Group {
      if let game = Binding($game) {
        GameScreen(game: game, isPreparing: isPreparing, onNewGame: startNewGame)
      } else {
        ProgressView("Preparing a puzzle…")
      }
    }
    .task {
      // The very first game is Easy.
      if game == nil { game = await Game.generate(.easy) }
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
