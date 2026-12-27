import SudokuGame

// Terminal front end. Only I/O lives here; the logic is in Session and Command.

var session = Session(game: .sample)

print(Session.help)

while true {
  print()
  print(BoardText.render(session.game, focus: session.focus))

  if let status = BoardText.status(session.game, focus: session.focus) {
    print(status)
  }

  if session.game.isSolved {
    print("\nSolved! Well done.")
    break
  }

  print("> ", terminator: "")

  guard let line = readLine() else { break }

  if line.allSatisfy(\.isWhitespace) { continue }

  guard let command = Command(parsing: line) else {
    print("Didn't get that. Type \"help\" for the commands.")
    continue
  }

  if command == .quit { break }

  if let message = session.handle(command) {
    print(message)
  }
}
