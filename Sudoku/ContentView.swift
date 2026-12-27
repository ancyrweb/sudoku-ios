import SudokuCore
import SwiftUI

struct ContentView: View {
    var body: some View {
        Text("Sudoku \(SudokuCore.size)×\(SudokuCore.size)")
            .font(.largeTitle)
    }
}

#Preview {
    ContentView()
}
