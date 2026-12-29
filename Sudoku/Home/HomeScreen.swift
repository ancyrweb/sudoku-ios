import SudokuGame
import SwiftUI

/// The first screen: welcomes the player, who continues the saved game, starts a new one
/// or follows a lesson, and can read about the game.
struct HomeScreen: View {
  /// The game to continue, if one was saved.
  let saved: Game?

  /// Whether a new puzzle is being generated.
  let isPreparing: Bool

  /// Goes back to the saved game.
  let onContinue: () -> Void

  /// Starts a new game at the given level, without asking: this screen asks first.
  let onNewGame: (Difficulty) -> Void

  /// How many lessons the player has learnt.
  let learntCount: Int

  /// Opens the learning page.
  let onLearn: () -> Void

  /// The level of a new game waiting for the player to confirm losing the saved one.
  @State private var pendingNewGame: Difficulty?

  @State private var isShowingAbout = false

  var body: some View {
    VStack(spacing: Theme.Space.huge) {
      VStack(spacing: Theme.Space.lg) {
        Logo()

        Text(unfinished == nil ? "Welcome to Neuf" : "Welcome back")
          .font(Theme.Font.display)

        Text("Nine digits, one solution.")
          .font(Theme.Font.body)
          .foregroundStyle(Theme.Palette.textMuted)
      }

      VStack(spacing: Theme.Space.xxxl) {
        if let unfinished {
          continueButton(unfinished)
        }

        newGame
        lessons
      }
      .disabled(isPreparing)
      .overlay {
        if isPreparing {
          ProgressView("Preparing a puzzle…")
            .padding(Theme.Space.xxl)
            .background(Theme.Palette.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
        }
      }
    }
    .frame(maxWidth: Theme.Size.homeWidth)
    .padding(Theme.Space.xxxl)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .overlay(alignment: .bottom) {
      Button("About Neuf") { isShowingAbout = true }
        .font(Theme.Font.detail)
        .padding(Theme.Space.xxl)
    }
    .sheet(isPresented: $isShowingAbout) { AboutView() }
    .alert(
      "Start a new \(pendingNewGame?.name ?? "") game?",
      isPresented: Binding(
        get: { pendingNewGame != nil },
        set: { if $0 == false { pendingNewGame = nil } }
      ),
      presenting: pendingNewGame
    ) { difficulty in
      Button("Start New Game", role: .destructive) { onNewGame(difficulty) }
      Button("Keep My Game", role: .cancel) {}
    } message: { _ in
      Text("Your current puzzle will be lost.")
    }
  }

  /// The saved game, if there is still something to play in it.
  private var unfinished: Game? {
    guard let saved, saved.isSolved == false else { return nil }

    return saved
  }

  private func continueButton(_ game: Game) -> some View {
    Button(action: onContinue) {
      VStack(spacing: Theme.Space.xs) {
        Text("Continue")
          .font(Theme.Font.sectionTitle)

        Text("\(game.difficulty.name) · \(game.elapsed.formatted(game.elapsed.clockFormat))")
          .font(Theme.Font.detail)
          .monospacedDigit()
          .opacity(Theme.Palette.detailOnAccent)
      }
      .frame(maxWidth: .infinity, minHeight: Theme.Size.mainButtonHeight)
    }
    .buttonStyle(.borderedProminent)
  }

  private var newGame: some View {
    VStack(spacing: Theme.Space.md) {
      Text("New Game")
        .font(Theme.Font.label)
        .foregroundStyle(Theme.Palette.textMuted)

      HStack(spacing: Theme.Space.md) {
        ForEach(Difficulty.allCases, id: \.self) { difficulty in
          Button {
            requestNewGame(difficulty)
          } label: {
            Text(difficulty.name)
              .font(Theme.Font.rowTitle)
              .frame(maxWidth: .infinity, minHeight: Theme.Size.keyHeight)
          }
          .buttonStyle(.bordered)
        }
      }
    }
  }

  private var lessons: some View {
    Button(action: onLearn) {
      HStack(spacing: Theme.Space.md) {
        Image(systemName: "graduationcap")
          .font(Theme.Font.rowIcon)

        VStack(alignment: .leading, spacing: Theme.Space.xxs) {
          Text("Learn")
            .font(Theme.Font.rowTitle)

          Text("\(learntCount) of \(Lesson.all.count) lessons learnt")
            .font(Theme.Font.detail)
            .foregroundStyle(Theme.Palette.textMuted)
        }

        Spacer()

        Image(systemName: "chevron.right")
          .foregroundStyle(Theme.Palette.textFaint)
      }
      .padding(.horizontal, Theme.Space.sm)
      .frame(maxWidth: .infinity, minHeight: Theme.Size.keyHeight)
    }
    .buttonStyle(.bordered)
  }

  /// Starts a new game, or asks first if the saved one would lose progress.
  private func requestNewGame(_ difficulty: Difficulty) {
    if saved?.isInProgress == true {
      pendingNewGame = difficulty
    } else {
      onNewGame(difficulty)
    }
  }
}

#Preview("First launch") {
  HomeScreen(
    saved: nil, isPreparing: false, onContinue: {}, onNewGame: { _ in }, learntCount: 0,
    onLearn: {})
}

#Preview("Coming back") {
  HomeScreen(
    saved: .sample, isPreparing: false, onContinue: {}, onNewGame: { _ in }, learntCount: 1,
    onLearn: {})
}
