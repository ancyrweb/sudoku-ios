import SudokuEngine
import SudokuGame

// Terminal front end. Only I/O lives here; the logic is in Launch, Session, Command,
// BoardText and Bench.

func play(_ session: inout Session) {
  print(Session.help)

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

    guard let line = readLine() else { return }

    if line.allSatisfy(\.isWhitespace) { continue }

    guard let command = Command(parsing: line) else {
      print("Didn't get that. Type \"help\" for the commands.")
      continue
    }

    if command == .quit { return }

    if let message = session.handle(command) {
      print(message)
    }
  }
}

func play(_ difficulty: Difficulty, using rng: some RandomNumberGenerator) {
  var rng = rng
  var session = Session(game: .generate(difficulty, using: &rng)) { difficulty in
    .generate(difficulty, using: &rng)
  }

  play(&session)
}

switch Launch(arguments: Array(CommandLine.arguments.dropFirst())) {
case .play(let difficulty, let seed?):
  play(difficulty, using: SeededGenerator(seed: seed))

case .play(let difficulty, nil):
  play(difficulty, using: SystemRandomNumberGenerator())

case .bench(let count):
  var rng = SystemRandomNumberGenerator()
  print(Bench.run(count: count, using: &rng))

case nil:
  print(Launch.usage)
}
