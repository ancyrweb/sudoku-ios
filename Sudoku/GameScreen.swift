import SudokuEngine
import SudokuGame
import SwiftUI

/// The game screen: the level and new-game menu, the board and the number pad.
struct GameScreen: View {
  @Binding var game: Game

  /// Whether a new puzzle is being generated.
  let isPreparing: Bool

  /// Starts a new game at the given level, without asking: this screen asks first.
  let onNewGame: (Difficulty) -> Void

  @State private var focus: Position?

  /// Whether digits go into notes rather than into cells.
  ///
  /// UI state, kept per screen.
  @State private var isTakingNotes = false

  /// The level of a new game waiting for the player to confirm losing the current one.
  @State private var pendingNewGame: Difficulty?

  var body: some View {
    GeometryReader { proxy in
      let isLandscape = proxy.size.width > proxy.size.height
      let layout =
        isLandscape
        ? AnyLayout(HStackLayout(spacing: 40))
        : AnyLayout(VStackLayout(spacing: 40))

      VStack(spacing: 24) {
        header

        layout {
          board
          numberPad(isLandscape: isLandscape)
        }
      }
      .padding(32)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .onChange(of: game.puzzle) { focus = nil }
    .alert(
      "Start a new \(pendingNewGame?.name ?? "") game?",
      isPresented: Binding(
        get: { pendingNewGame != nil },
        set: { if $0 == false { pendingNewGame = nil } }
      ),
      presenting: pendingNewGame
    ) { difficulty in
      Button("Start New Game", role: .destructive) { onNewGame(difficulty) }
      Button("Keep Playing", role: .cancel) {}
    } message: { _ in
      Text("Your current puzzle will be lost.")
    }
  }

  private var header: some View {
    HStack {
      Text(game.difficulty.name)
        .font(.title.weight(.semibold))

      Spacer()

      Button(action: hint) {
        Label("Hint", systemImage: "lightbulb")
          .font(.title3)
      }
      .disabled(isPreparing || game.isSolved)
      .padding(.trailing, 16)

      Menu {
        ForEach(Difficulty.allCases, id: \.self) { difficulty in
          Button(difficulty.name) { requestNewGame(difficulty) }
        }
      } label: {
        Label("New Game", systemImage: "plus.circle")
          .font(.title3)
      }
      .disabled(isPreparing)
    }
  }

  private var board: some View {
    BoardView(game: game, focus: focus, onSelect: select)
      .overlay {
        if isPreparing {
          ProgressView()
            .controlSize(.large)
        } else if game.isSolved {
          SolvedBanner()
            .transition(.scale(scale: 0.6).combined(with: .opacity))
        }
      }
      .animation(.spring(duration: 0.5, bounce: 0.4), value: game.isSolved)
  }

  private func numberPad(isLandscape: Bool) -> some View {
    NumberPad(
      arrangement: isLandscape ? .block : .row,
      isTakingNotes: $isTakingNotes,
      onDigit: enter,
      onErase: erase
    )
    .disabled(canEdit == false)
  }

  private func select(_ position: Position) {
    if position != focus { SoundPlayer.shared.play(.select) }

    focus = position
  }

  /// Reveals a digit and focuses its cell, so the player sees where it went.
  private func hint() {
    var rng = SystemRandomNumberGenerator()

    guard let position = try? game.revealHint(using: &rng) else { return }

    focus = position
    SoundPlayer.shared.play(.reveal)
  }

  /// Starts a new game, or asks first if the current one would lose progress.
  private func requestNewGame(_ difficulty: Difficulty) {
    if game.isInProgress {
      pendingNewGame = difficulty
    } else {
      onNewGame(difficulty)
    }
  }

  /// Whether the focused cell can take a digit: no new puzzle is being prepared, the
  /// game isn't over, a cell is focused, and it isn't a given.
  private var canEdit: Bool {
    guard isPreparing == false, game.isSolved == false, let focus else { return false }

    return game.cell(at: focus).isGiven == false
  }

  // The pad is disabled on givens and once solved. What the game can still refuse
  // (notes in a cell holding a digit) is ignored: the game stays unchanged, which is
  // the rule, and the cell shows why (it holds a digit). A refused key makes no sound.

  private func enter(_ digit: Digit) {
    guard let focus else { return }

    do {
      if isTakingNotes {
        try game.toggleNote(digit, at: focus)
        SoundPlayer.shared.play(.note)
      } else {
        try game.place(digit, at: focus)
        SoundPlayer.shared.play(.place)
      }
    } catch {}
  }

  private func erase() {
    guard let focus else { return }

    do {
      try game.clear(at: focus)
      SoundPlayer.shared.play(.erase)
    } catch {}
  }
}

#Preview {
  @Previewable @State var game = Game.sample

  GameScreen(game: $game, isPreparing: false, onNewGame: { _ in })
}
