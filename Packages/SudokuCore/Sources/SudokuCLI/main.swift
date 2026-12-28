import SudokuEngine
import SudokuGame
import SudokuStorage

// Terminal front end. Only I/O lives here; the logic is in Launch, Session, Command,
// BoardText and Bench, and in SavedGames for resuming.

let saved = SavedGames(store: FileGameStore.applicationSupport(fileName: "cli-game.json"))

func save(_ game: Game) {
  do {
    try saved.save(game)
  } catch {
    print("Couldn't save the game: \(error.localizedDescription)")
  }
}

func play(_ session: inout Session) {
  print(Session.help)
  save(session.game)

  while true {
    print()
    print(BoardText.render(session.game, focus: session.focus))

    if let status = BoardText.status(session.game, focus: session.focus) {
      print(status)
    }

    if session.game.isSolved {
      print("\nSolved! Well done. Type \"new\" to play again, or \"quit\".")
    }

    print("> ", terminator: "")

    let asked = ContinuousClock.now

    guard let line = readLine() else { return }

    session.spend(ContinuousClock.now - asked)

    if line.allSatisfy(\.isWhitespace) { continue }

    guard let command = Command(parsing: line) else {
      print("Didn't get that. Type \"help\" for the commands.")
      continue
    }

    if command == .quit {
      save(session.game)
      return
    }

    if let message = session.handle(command) {
      print(message)
    }

    save(session.game)
  }
}

func play(_ game: Game, using rng: some RandomNumberGenerator) {
  var rng = rng
  var session = Session(game: game, rng: SystemRandomNumberGenerator()) { difficulty in
    .generate(difficulty, using: &rng)
  }

  play(&session)
}

switch Launch(arguments: Array(CommandLine.arguments.dropFirst())) {
case .resume:
  play(await saved.resume(), using: SystemRandomNumberGenerator())

case .play(let difficulty, let seed?):
  var rng = SeededGenerator(seed: seed)
  play(.generate(difficulty, using: &rng), using: rng)

case .play(let difficulty, nil):
  var rng = SystemRandomNumberGenerator()
  play(.generate(difficulty, using: &rng), using: rng)

case .bench(let count):
  var rng = SystemRandomNumberGenerator()
  print(Bench.run(count: count, using: &rng))

case nil:
  print(Launch.usage)
}
