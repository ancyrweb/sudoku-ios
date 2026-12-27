import SudokuGame
import SwiftUI

/// The root view: prepares a puzzle, then shows the game.
struct ContentView: View {
  @State private var game: Game?

  var body: some View {
    Group {
      if let game = Binding($game) {
        GameScreen(game: game)
      } else {
        ProgressView("Preparing a puzzle…")
      }
    }
    .task {
      // Generated off the main thread, so the loading state stays responsive.
      if game == nil { game = await Game.generate() }
    }
  }
}

#Preview {
  ContentView()
}
