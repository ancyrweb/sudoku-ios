import SudokuEngine
import SudokuGame
import SwiftUI

/// The game screen: the board and the number pad.
struct GameScreen: View {
  @Binding var game: Game
  @State private var focus: Position?

  var body: some View {
    GeometryReader { proxy in
      let isLandscape = proxy.size.width > proxy.size.height
      let layout =
        isLandscape
        ? AnyLayout(HStackLayout(spacing: 40))
        : AnyLayout(VStackLayout(spacing: 40))

      layout {
        BoardView(game: game, focus: $focus)
          .overlay {
            if game.isSolved {
              SolvedBanner()
                .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
          }
          .animation(.spring(duration: 0.5, bounce: 0.4), value: game.isSolved)

        NumberPad(
          arrangement: isLandscape ? .block : .row,
          onDigit: place,
          onErase: erase
        )
        .disabled(canEdit == false)
      }
      .padding(32)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }

  /// Whether the focused cell can take a digit: the game isn't over, a cell is focused,
  /// and it isn't a given.
  private var canEdit: Bool {
    guard game.isSolved == false, let focus else { return false }

    return game.cell(at: focus).isGiven == false
  }

  // The pad is disabled on givens and once solved, so a refused move can only come
  // from a race with focus changes. Ignoring it leaves the game unchanged, which is
  // the rule.

  private func place(_ digit: Digit) {
    guard let focus else { return }

    try? game.place(digit, at: focus)
  }

  private func erase() {
    guard let focus else { return }

    try? game.clear(at: focus)
  }
}

#Preview {
  @Previewable @State var game = Game.sample

  GameScreen(game: $game)
}
