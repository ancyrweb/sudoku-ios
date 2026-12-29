import SudokuEngine
import SudokuGame
import SwiftUI

/// The game screen: the way home, the level, the time, hint, solve and the new-game
/// menu, then the board and the number pad.
struct GameScreen: View {
  @Binding var game: Game

  /// Whether a new puzzle is being generated.
  let isPreparing: Bool

  /// Starts a new game at the given level, without asking: this screen asks first.
  let onNewGame: (Difficulty) -> Void

  /// Goes back to the home screen, leaving the game as it is.
  let onHome: () -> Void

  @Environment(\.scenePhase) private var scenePhase

  @State private var focus: Position?

  /// Whether digits go into notes rather than into cells.
  ///
  /// UI state, kept per screen.
  @State private var isTakingNotes = false

  /// The cells pointed out to the player, for holding the digit of a note just refused.
  ///
  /// Emptied after a moment, or by the player's next move.
  @State private var refusedBy: Set<Position> = []

  /// The level of a new game waiting for the player to confirm losing the current one.
  @State private var pendingNewGame: Difficulty?

  /// Whether the player is being asked to confirm revealing the solution.
  @State private var isConfirmingSolve = false

  /// Whether the game is filling in the solution, one cell after the other.
  @State private var isSolving = false

  var body: some View {
    GeometryReader { proxy in
      let isLandscape = proxy.size.width > proxy.size.height
      let layout =
        isLandscape
        ? AnyLayout(HStackLayout(spacing: Theme.Space.huge))
        : AnyLayout(VStackLayout(spacing: Theme.Space.huge))

      VStack(spacing: Theme.Space.xxl) {
        header

        layout {
          board
          numberPad(isLandscape: isLandscape)
        }
      }
      .padding(Theme.Space.xxxl)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .onChange(of: game.puzzle) {
      focus = nil
      refusedBy = []
    }
    .task(id: refusedBy) {
      guard refusedBy.isEmpty == false else { return }

      // Cancelled, and so restarted, if another note is refused meanwhile.
      guard (try? await Task.sleep(for: Theme.Motion.pointOutDuration)) != nil else { return }

      refusedBy = []
    }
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
    .alert("Reveal the solution?", isPresented: $isConfirmingSolve) {
      Button("Reveal", role: .destructive) { startSolving() }
      Button("Keep Playing", role: .cancel) {}
    } message: {
      Text("The game will finish the puzzle for you.")
    }
    .task(id: isClockRunning) {
      guard isClockRunning else { return }

      await runClock()
    }
    .task(id: isSolving) {
      guard isSolving else { return }

      await revealSolution()
      isSolving = false
    }
  }

  private var header: some View {
    HStack {
      Button(action: onHome) {
        Label("Home", systemImage: "house")
          .labelStyle(.iconOnly)
          .font(Theme.Font.body)
      }
      .disabled(isSolving)
      .padding(.trailing, Theme.Space.lg)

      Text(game.difficulty.name)
        .font(Theme.Font.screenTitle)

      Spacer()

      Label {
        Text(game.elapsed, format: game.elapsed.clockFormat)
          .monospacedDigit()
      } icon: {
        Image(systemName: "clock")
      }
      .font(Theme.Font.body)
      .foregroundStyle(Theme.Palette.textMuted)
      .accessibilityLabel("Time spent")
      .accessibilityValue(
        Text(game.elapsed, format: .units(allowed: [.hours, .minutes, .seconds])))

      Spacer()

      Button(action: hint) {
        Label("Hint", systemImage: "lightbulb")
          .font(Theme.Font.body)
      }
      .disabled(isBusy || game.isSolved)

      Button {
        isConfirmingSolve = true
      } label: {
        Label("Solve", systemImage: "wand.and.stars")
          .font(Theme.Font.body)
      }
      .disabled(isBusy || game.isSolved)
      .padding(.horizontal, Theme.Space.lg)

      Menu {
        ForEach(Difficulty.allCases, id: \.self) { difficulty in
          Button(difficulty.name) { requestNewGame(difficulty) }
        }
      } label: {
        Label("New Game", systemImage: "plus.circle")
          .font(Theme.Font.body)
      }
      .disabled(isBusy)
    }
  }

  /// Whether time counts: the player is looking at a puzzle that is theirs to solve.
  private var isClockRunning: Bool {
    scenePhase == .active && isBusy == false && game.isSolved == false
  }

  /// Reports each second spent to the game, until the clock stops running.
  private func runClock() async {
    while (try? await Task.sleep(for: .seconds(1))) != nil {
      game.spend(.seconds(1))
    }
  }

  /// Whether the grid is out of the player's hands: a new puzzle is being prepared, or
  /// the game is filling in the solution.
  private var isBusy: Bool { isPreparing || isSolving }

  private var board: some View {
    BoardView(game: game, focus: focus, pointedOut: refusedBy, onSelect: select)
      .animation(Theme.Motion.pointOut, value: refusedBy)
      .overlay {
        if isPreparing {
          ProgressView()
            .controlSize(.large)
        } else if game.isSolved {
          SolvedBanner()
            .transition(.scale(scale: 0.6).combined(with: .opacity))
        }
      }
      .animation(Theme.Motion.celebrate, value: game.isSolved)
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
    refusedBy = []
  }

  /// Reveals a digit and focuses its cell, so the player sees where it went.
  private func hint() {
    var rng = SystemRandomNumberGenerator()

    guard let position = try? game.revealHint(using: &rng) else { return }

    focus = position
    SoundPlayer.shared.play(.reveal)
  }

  private func startSolving() {
    focus = nil
    isSolving = true
  }

  /// Fills in the solution one cell after the other, at a pace the player can watch.
  private func revealSolution() async {
    var rng = SystemRandomNumberGenerator()

    while game.isSolved == false, Task.isCancelled == false {
      guard (try? game.revealHint(using: &rng)) != nil else { return }

      SoundPlayer.shared.play(.fill)
      try? await Task.sleep(for: Theme.Motion.solveStep)
    }
  }

  /// Starts a new game, or asks first if the current one would lose progress.
  private func requestNewGame(_ difficulty: Difficulty) {
    if game.isInProgress {
      pendingNewGame = difficulty
    } else {
      onNewGame(difficulty)
    }
  }

  /// Whether the focused cell can take a digit: the grid is in the player's hands, the
  /// game isn't over, a cell is focused, and it isn't a given.
  private var canEdit: Bool {
    guard isBusy == false, game.isSolved == false, let focus else { return false }

    return game.cell(at: focus).isGiven == false
  }

  // The pad is disabled on givens and once solved. A note the rules exclude is refused
  // and the cells holding its digit are pointed out. What else the game can refuse
  // (notes in a cell holding a digit) is ignored: the game stays unchanged, which is
  // the rule, and the cell shows why (it holds a digit). A refused key makes no sound.

  private func enter(_ digit: Digit) {
    guard let focus else { return }

    refusedBy = []

    do {
      if isTakingNotes {
        try game.toggleNote(digit, at: focus)
        SoundPlayer.shared.play(.note)
      } else {
        try game.place(digit, at: focus)
        SoundPlayer.shared.play(.place)
      }
    } catch MoveError.noteIsRuledOut(_, let holders) {
      refusedBy = Set(holders)
    } catch {}
  }

  private func erase() {
    guard let focus else { return }

    refusedBy = []

    do {
      try game.clear(at: focus)
      SoundPlayer.shared.play(.erase)
    } catch {}
  }
}

#Preview {
  @Previewable @State var game = Game.sample

  GameScreen(game: $game, isPreparing: false, onNewGame: { _ in }, onHome: {})
}
