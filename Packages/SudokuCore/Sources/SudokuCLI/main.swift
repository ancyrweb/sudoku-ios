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
      print("\nSolved! Well done.")
      return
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

switch Launch(arguments: Array(CommandLine.arguments.dropFirst())) {
case .play(let seed?):
  var rng = SeededGenerator(seed: seed)
  var session = Session(game: .generate(using: &rng))
  play(&session)

case .play(nil):
  var rng = SystemRandomNumberGenerator()
  var session = Session(game: .generate(using: &rng))
  play(&session)

case .bench(let count):
  var rng = SystemRandomNumberGenerator()
  print(Bench.run(count: count, using: &rng))

case nil:
  print(Launch.usage)
}
