import SudokuGame
import SwiftUI

struct ContentView: View {
    @State private var game = Game.sample

    var body: some View {
        BoardView(game: game)
            .padding(32)
    }
}

#Preview {
    ContentView()
}
