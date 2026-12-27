import SudokuEngine
import SudokuGame
import SwiftUI

struct ContentView: View {
  @State private var game = Game.sample
  @State private var focus: Position?

  var body: some View {
    BoardView(game: game, focus: $focus)
      .padding(32)
  }
}

#Preview {
  ContentView()
}
