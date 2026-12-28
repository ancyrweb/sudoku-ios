import SudokuEngine
import SudokuGame
import SudokuStorage

// Terminal front end. Only I/O lives here; the logic is in Launch, Session, Classroom,
// Command, BoardText and Bench, and in SavedGames for resuming.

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

let savedLearning = SavedLearning(
  store: FileGameStore.applicationSupport(fileName: "cli-learning.json"))

func learn(_ name: String, using rng: inout some RandomNumberGenerator) {
  guard let lesson = Lesson.all.first(where: { $0.id == name }) else {
    print("There is no lesson called \"\(name)\".\n")
    print(Classroom.catalog(savedLearning.load()))
    return
  }

  var classroom = Classroom(lesson: lesson.start(using: &rng), progress: savedLearning.load())

  print(Classroom.help)

  while classroom.isOver == false {
    print()
    print(classroom.screen)
    print("> ", terminator: "")

    guard let line = readLine() else { return }

    if Command(parsing: line) == .quit { return }

    if let message = classroom.handle(line) {
      print()
      print(message)
    }
  }

  do {
    try savedLearning.save(classroom.progress)
  } catch {
    print("Couldn't save your progress: \(error.localizedDescription)")
  }

  print()
  print(classroom.screen)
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

case .learn(nil, _):
  print(Classroom.catalog(savedLearning.load()))

case .learn(let name?, let seed?):
  var rng = SeededGenerator(seed: seed)
  learn(name, using: &rng)

case .learn(let name?, nil):
  var rng = SystemRandomNumberGenerator()
  learn(name, using: &rng)

case .bench(let count):
  var rng = SystemRandomNumberGenerator()
  print(Bench.run(count: count, using: &rng))

case nil:
  print(Launch.usage)
}
