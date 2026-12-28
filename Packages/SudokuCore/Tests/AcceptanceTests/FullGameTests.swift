// Acceptance tests: whole games played through the public API of the engine and the
// game layer, with no front end and no `@testable`. Each step names the story whose
// acceptance criteria it demonstrates (see STORIES.md).

import Foundation
import SudokuEngine
import SudokuGame
import SudokuStorage
import Testing

@Suite("Playing a full game")
struct FullGameTests {
  /// The solution of `Game.sample`, as a player would work it out.
  let solution = Grid(
    """
    534678912
    672195348
    198342567
    859761423
    426853791
    713924856
    961537284
    287419635
    345286179
    """)!

  @Test("From the first look to the last digit, with a few mistakes on the way")
  func playsTheSampleToTheEnd() throws {
    // S1 — Read a puzzle: givens are told apart from empty cells.
    var game = Game.sample
    let givens = Position.all.filter { game.cell(at: $0).isGiven }
    let toFill = Position.all.filter { game.cell(at: $0) == .empty }

    #expect(givens.count == 30)
    #expect(toFill.count == 51)
    #expect(game.isSolved == false)

    // S2 — Focus on a cell: the player sees the 20 cells that constrain it.
    let r1c3 = try #require(Position(row: 0, column: 2))

    #expect(r1c3.peers.count == 20)
    #expect(r1c3.peers.compactMap { game.board[$0] }.contains(Digit(5)!))  // so no 5 here

    // S3 — Fill and clear: givens can't be touched; any digit goes in an empty cell,
    // even a wrong one, and can be changed or cleared.
    let r1c1 = try #require(Position(row: 0, column: 0))

    #expect(throws: MoveError.cellIsGiven) { try game.place(Digit(9)!, at: r1c1) }
    #expect(game.cell(at: r1c1) == .given(Digit(5)!))

    try game.place(Digit(5)!, at: r1c3)  // breaks the rules: row 1 already has a 5
    #expect(game.cell(at: r1c3) == .entry(Digit(5)!))

    try game.place(Digit(2)!, at: r1c3)  // a second thought, still wrong
    try game.clear(at: r1c3)  // start over on this cell
    #expect(game.cell(at: r1c3) == .empty)

    // S4 — Finish: fill every cell, with one mistake left in the last one.
    let last = try #require(toFill.last)
    let wrong = try #require(Digit.all.first { $0 != solution[last] })

    for position in toFill where position != last {
      try game.place(solution[position]!, at: position)
    }

    try game.place(wrong, at: last)

    #expect(game.board.filledCount == 81)
    #expect(game.isSolved == false)  // full, but not solved, and no hint where

    // Fixing the mistake solves the puzzle the moment the digit goes in...
    try game.place(solution[last]!, at: last)

    #expect(game.isSolved)
    #expect(game.board == solution)

    // ...and the game is over: nothing can change any more.
    let finished = game

    #expect(throws: MoveError.gameIsOver) { try game.clear(at: last) }
    #expect(throws: MoveError.gameIsOver) { try game.place(Digit(1)!, at: r1c3) }
    #expect(game == finished)
  }

  @Test("A fresh puzzle every time, each with a single solution, played to the end")
  func playsAGeneratedPuzzleToTheEnd() async throws {
    // S5 — a new game is a newly generated puzzle, different from the last one.
    var game = await Game.generate(.medium)
    let previous = await Game.generate(.medium)

    #expect(game.puzzle != previous.puzzle)
    #expect(game.board == game.puzzle)  // nothing placed yet

    // Exactly one solution, so it can be solved by logic alone.
    #expect(Solver.countSolutions(of: game.puzzle) == 1)

    // Play it out as a player who found that solution would.
    let solution = try #require(Solver.solve(game.puzzle))

    for position in Position.all where game.cell(at: position) == .empty {
      #expect(game.isSolved == false)
      try game.place(solution[position]!, at: position)
    }

    #expect(game.isSolved)
  }

  @Test("Choosing a level, and starting over only when nothing would be lost")
  func choosesALevelAndStartsOver() async throws {
    // S6 — harder levels never start with more givens, and the game always tells which
    // level it is.
    var easy = await Game.generate(.easy)
    let medium = await Game.generate(.medium)
    let hard = await Game.generate(.hard)

    #expect(easy.difficulty == .easy)
    #expect(medium.difficulty == .medium)
    #expect(hard.difficulty == .hard)
    #expect(easy.puzzle.filledCount > medium.puzzle.filledCount)
    #expect(medium.puzzle.filledCount >= hard.puzzle.filledCount)

    // An untouched game can be replaced without asking.
    #expect(easy.isInProgress == false)

    // Once the player has placed a digit, replacing it needs their confirmation...
    let cell = try #require(Position.all.first { easy.cell(at: $0) == .empty })
    try easy.place(Digit(1)!, at: cell)

    #expect(easy.isInProgress)

    // ...and a solved game is over, so it can be replaced freely again.
    let solution = try #require(Solver.solve(easy.puzzle))

    for position in Position.all where easy.cell(at: position).isGiven == false {
      try easy.place(solution[position]!, at: position)
    }

    #expect(easy.isSolved)
    #expect(easy.isInProgress == false)
  }

  @Test("Coming back to a game, across sessions, with a save on this device")
  func picksUpWhereItWasLeft() async throws {
    let file = URL.temporaryDirectory.appending(components: "sudoku-\(UUID())", "game.json")

    // S7 — the very first time, there is nothing to resume: an Easy game starts.
    var game = await SavedGames(store: FileGameStore(url: file)).resume()

    #expect(game.difficulty == .easy)
    #expect(game.isInProgress == false)

    // Progress is kept after every change, without the player ever saving.
    let cells = Position.all.filter { game.cell(at: $0) == .empty }.prefix(3)

    for cell in cells {
      try game.place(Digit(1)!, at: cell)
      try SavedGames(store: FileGameStore(url: file)).save(game)
    }

    // The app is closed; coming back later, the game is exactly as it was.
    let resumed = await SavedGames(store: FileGameStore(url: file)).resume()

    #expect(resumed == game)
    #expect(resumed.isInProgress)

    // A save that can't be read is dropped, and a new Easy game starts instead.
    try Data("not a game".utf8).write(to: file)

    let fresh = await SavedGames(store: FileGameStore(url: file)).resume()

    #expect(fresh.difficulty == .easy)
    #expect(fresh.isInProgress == false)
    #expect(FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) == false)
  }

  @Test("Taking notes while reasoning, and keeping them across sessions")
  func takesNotes() async throws {
    let file = URL.temporaryDirectory.appending(components: "sudoku-\(UUID())", "game.json")
    var game = Game.sample
    let r1c3 = try #require(Position(row: 0, column: 2))
    let r1c1 = try #require(Position(row: 0, column: 0))
    let (one, two, four) = (Digit(1)!, Digit(2)!, Digit(4)!)

    // S8 — any mix of notes in an empty cell; they are only reminders.
    try game.toggleNote(one, at: r1c3)
    try game.toggleNote(two, at: r1c3)
    try game.toggleNote(four, at: r1c3)
    try game.toggleNote(two, at: r1c3)  // ruled out

    #expect(game.notes(at: r1c3) == [one, four])
    #expect(game.cell(at: r1c3) == .empty)
    #expect(game.isInProgress)  // notes alone are work worth keeping

    // Givens never take notes.
    #expect(throws: MoveError.cellIsGiven) { try game.toggleNote(one, at: r1c1) }

    // Trying a digit hides the notes, which can't change meanwhile...
    try game.place(four, at: r1c3)

    #expect(game.notes(at: r1c3).isEmpty)
    #expect(throws: MoveError.cellHasDigit) { try game.toggleNote(one, at: r1c3) }

    // ...and changing one's mind brings them back.
    try game.clear(at: r1c3)

    #expect(game.notes(at: r1c3) == [one, four])

    // Notes are kept with the rest of the progress.
    try SavedGames(store: FileGameStore(url: file)).save(game)

    #expect(await SavedGames(store: FileGameStore(url: file)).resume() == game)

    // Clearing a cell without a digit wipes its notes.
    try game.clear(at: r1c3)

    #expect(game.notes(at: r1c3).isEmpty)
    #expect(game.isInProgress == false)
  }

  @Test("Spotting every instance of a digit")
  func spotsADigit() throws {
    var game = Game.sample
    let r1c1 = try #require(Position(row: 0, column: 0))  // a given 5
    let r1c3 = try #require(Position(row: 0, column: 2))
    let r3c7 = try #require(Position(row: 2, column: 6))
    let five = Digit(5)!

    // S9 — focusing a 5 brings out the other 5s, givens and the player's alike...
    try game.place(five, at: r1c3)
    var highlights = game.highlights(focus: r1c1)

    #expect(highlights.digit == five)
    #expect(highlights.holdsDigit(r1c3))
    #expect(Position.all.filter(highlights.holdsDigit).count == 3)

    // ...and 5 in notes.
    try game.clear(at: r1c3)
    try game.toggleNote(five, at: r3c7)
    highlights = game.highlights(focus: r1c1)

    #expect(highlights.holdsDigit(r1c3) == false)  // follows the change immediately
    #expect(game.notes(at: r3c7).contains(five) && highlights.emphasizes(note: five))

    // An empty cell brings out no digit, though its peers still stand out (S2).
    highlights = game.highlights(focus: r1c3)

    #expect(highlights.digit == nil)
    #expect(Position.all.contains(where: highlights.holdsDigit) == false)
    #expect(highlights.isPeer(r1c1))
  }

  @Test("Seeing conflicts as they happen")
  func seesConflicts() throws {
    var game = Game.sample
    let r1c1 = try #require(Position(row: 0, column: 0))  // a given 5
    let r1c3 = try #require(Position(row: 0, column: 2))  // the solution has 4 here

    // S10 — a repeated digit flags every cell involved, the given included.
    try game.place(Digit(5)!, at: r1c3)

    #expect(game.conflicts == [r1c1, r1c3])

    // A wrong digit that breaks no rule isn't flagged: the solution is never consulted.
    try game.place(Digit(1)!, at: r1c3)

    #expect(game.conflicts.isEmpty)

    // Notes never conflict, and clearing resolves a conflict at once.
    try game.place(Digit(5)!, at: r1c3)
    try game.clear(at: r1c3)
    try game.toggleNote(Digit(1)!, at: r1c3)

    #expect(game.conflicts.isEmpty)
  }

  @Test("Being stopped from noting an impossible digit")
  func refusesImpossibleNotes() throws {
    var game = Game.sample
    let r1c1 = try #require(Position(row: 0, column: 0))  // a given 5
    let r1c3 = try #require(Position(row: 0, column: 2))  // the solution has 4 here
    let r2c2 = try #require(Position(row: 1, column: 1))
    let (one, four, five) = (Digit(1)!, Digit(4)!, Digit(5)!)

    // S21 — a digit that stands in the cell's row, column or box can't be noted, and
    // the player is told which cells hold it.
    #expect(throws: MoveError.noteIsRuledOut(five, by: [r1c1])) {
      try game.toggleNote(five, at: r1c3)
    }
    #expect(game.cells(rulingOut: five, at: r1c3) == [r1c1])
    #expect(game.notes(at: r1c3).isEmpty)

    // Only the rules are checked: a wrong digit that breaks none can be noted.
    try game.toggleNote(one, at: r1c3)
    try game.toggleNote(four, at: r2c2)

    #expect(game.notes(at: r1c3) == [one])

    // The player's own digits rule notes out too. A note taken before is kept, and can
    // always be removed, but not put back.
    try game.place(four, at: r1c3)

    #expect(game.notes(at: r2c2) == [four])

    try game.toggleNote(four, at: r2c2)

    #expect(game.notes(at: r2c2).isEmpty)
    #expect(throws: MoveError.noteIsRuledOut(four, by: [r1c3])) {
      try game.toggleNote(four, at: r2c2)
    }
  }

  @Test("Getting unstuck with hints")
  func getsHints() throws {
    var game = Game.sample
    var rng = SeededGenerator(seed: 13)
    let r1c3 = try #require(Position(row: 0, column: 2))
    let wrong = try #require(Digit.all.first { $0 != solution[r1c3] })

    // S13 — a hint puts the right digit in an empty cell, and says which.
    let revealed = try game.revealHint(using: &rng)

    #expect(Game.sample.cell(at: revealed) == .empty)
    #expect(game.cell(at: revealed) == .entry(solution[revealed]!))
    #expect(game.isInProgress)

    // A revealed digit is the player's to change, like any other.
    try game.clear(at: revealed)
    #expect(game.cell(at: revealed) == .empty)

    // Hints fill the empty cells first, leaving the player's mistake alone...
    try game.place(wrong, at: r1c3)

    while game.board.filledCount < 81 { try game.revealHint(using: &rng) }

    #expect(game.cell(at: r1c3) == .entry(wrong))
    #expect(game.isSolved == false)

    // ...then the next one corrects it, and here that solves the puzzle.
    #expect(try game.revealHint(using: &rng) == r1c3)
    #expect(game.isSolved)
    #expect(throws: MoveError.gameIsOver) { try game.revealHint(using: &rng) }

    // S14 — the game finishes a puzzle the same way, one digit after the other, and
    // the result is a solved game like any other.
    var abandoned = Game.sample
    var steps = 0

    while abandoned.isSolved == false {
      try abandoned.revealHint(using: &rng)
      steps += 1
    }

    #expect(steps == 51)
    #expect(abandoned.board == solution)
    #expect(abandoned.isInProgress == false)
  }

  @Test("Keeping track of the time spent")
  func keepsTime() throws {
    let file = URL.temporaryDirectory.appending(components: "sudoku-\(UUID())", "game.json")
    let saved = SavedGames(store: FileGameStore(url: file))
    var game = Game.sample
    let toFill = Position.all.filter { game.cell(at: $0) == .empty }

    // S15 — a game starts at zero and adds up the time the player spends in it. Time
    // alone isn't progress: the game can still be replaced without asking.
    #expect(game.elapsed == .zero)

    game.spend(.seconds(40))
    game.spend(.seconds(35))

    #expect(game.elapsed == .seconds(75))
    #expect(game.isInProgress == false)

    // The time comes back with the rest of the game.
    try saved.save(game)
    game = try #require(saved.load())

    #expect(game.elapsed == .seconds(75))

    // Once the puzzle is solved, the time stops for good.
    for position in toFill { try game.place(solution[position]!, at: position) }
    game.spend(.seconds(60))

    #expect(game.isSolved)
    #expect(game.elapsed == .seconds(75))
  }

  @Test("Learning a technique")
  func learnsTheNakedSingle() throws {
    var rng = SeededGenerator(seed: 18)

    // S18 — a lesson explains the technique in words first, page after page...
    let lesson = try #require(Lesson.all.first { $0.id == "naked-single" })
    var session = lesson.start(practice: 2, using: &rng)

    for page in lesson.pages {
      #expect(session.current == .reading(page))
      try session.advance()
    }

    // ...then shows it on a board: one cell, and why only one digit fits.
    guard case .example(let example) = session.current else {
      Issue.record("An example should follow the explanation")
      return
    }

    #expect(example.board.candidates(at: example.single.position) == [example.single.digit])
    #expect(example.text.contains(example.single.position.description))
    try session.advance()

    // Then it is the player's turn, first on a cell that is pointed out. A wrong answer
    // is explained, counted, and can be tried again; the lesson waits for the right one.
    guard case .exercise(let guided) = session.current, let target = guided.target else {
      Issue.record("A guided exercise should follow the example")
      return
    }

    let answer = try #require(guided.solutions.first)
    let wrong = try #require(Digit.all.first { $0 != answer.digit })

    #expect(try session.answer(wrong, at: target).isCorrect == false)
    #expect(session.mistakes == 1)
    #expect(throws: LessonError.exerciseNotSolved) { try session.advance() }

    #expect(try session.answer(answer.digit, at: target) == .correct(answer))
    try session.advance()

    // The last exercises leave the player to find the cell: any naked single is right.
    while case .exercise(let exercise) = session.current {
      let found = try #require(exercise.solutions.last)

      #expect(exercise.target == nil)
      #expect(try session.answer(found.digit, at: found.position).isCorrect)
      try session.advance()
    }

    #expect(session.isComplete)
    #expect(session.completedSteps == lesson.pages.count + 4)
    #expect(session.mistakes == 1)

    // S19 — the lesson is now learnt, and that is still known the next time.
    let file = URL.temporaryDirectory.appending(components: "sudoku-\(UUID())", "learning.json")
    let saved = SavedLearning(store: FileGameStore(url: file))
    var progress = saved.load()

    #expect(progress.hasLearnt(lesson) == false)

    progress.record(session)
    try saved.save(progress)

    #expect(saved.load().learntLessons == [lesson])
    #expect(saved.load().record(for: lesson)?.fewestMistakes == 1)

    // Following it again adds to the record and keeps the best go.
    var again = lesson.start(practice: 0, using: &rng)
    for _ in 0...lesson.pages.count { try again.advance() }  // the pages and the example

    guard case .exercise(let exercise) = again.current, let single = exercise.solutions.first
    else {
      Issue.record("The lesson should end on an exercise")
      return
    }

    try again.answer(single.digit, at: single.position)
    try again.advance()
    progress.record(again)

    #expect(progress.record(for: lesson)?.completions == 2)
    #expect(progress.record(for: lesson)?.fewestMistakes == 0)

    // S20 — the handbook's other lessons are read page by page, and learnt the same way.
    let chapter = try #require(Handbook.shared.chapters.first { $0.title == "Naked tuples" })
    let pair = try #require(chapter.lessons.first { $0.id == "naked-pair" })
    var reading = pair.start(using: &rng)

    #expect(reading.steps == pair.pages.map(LessonStep.reading))
    #expect(progress.status(of: pair) == "Not learnt yet")

    while reading.isComplete == false { try reading.advance() }

    progress.record(reading)

    #expect(progress.status(of: pair) == "Read once")
    #expect(progress.learntLessons == [lesson, pair])
  }

  @Test("Levels that match the reasoning a puzzle needs")
  func levelsMatchTheReasoning() async throws {
    let file = URL.temporaryDirectory.appending(components: "sudoku-\(UUID())", "game.json")
    var ratings: [Difficulty: Technique] = [:]

    // S11 — each level's puzzle is solved by logic alone, and its hardest step belongs
    // to that level: never easier, never harder, never a guess.
    for level in Difficulty.allCases {
      let game = await Game.generate(level)
      let hardest = try #require(Grader.hardestTechnique(toSolve: game.puzzle))

      #expect(level.techniques.contains(hardest), "\(level.name): \(hardest.name)")
      ratings[level] = hardest
    }

    #expect(ratings[.easy]! < ratings[.medium]!)
    #expect(ratings[.medium]! < ratings[.hard]!)

    // A saved game keeps the level it was started at.
    let saved = SavedGames(store: FileGameStore(url: file))
    try saved.save(await Game.generate(.hard))

    #expect(saved.load()?.difficulty == .hard)
  }
}
