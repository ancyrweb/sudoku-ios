import SudokuEngine
import Testing

@testable import SudokuGame

struct GameTests {
  @Test func puzzleDigitsAreGivens() throws {
    let game = Game.sample
    let topLeft = try #require(Position(row: 0, column: 0))

    #expect(game.cell(at: topLeft) == .given(try #require(Digit(5))))
    #expect(game.cell(at: topLeft).isGiven)
  }

  @Test func otherCellsStartEmpty() throws {
    let game = Game.sample
    let position = try #require(Position(row: 0, column: 2))

    #expect(game.cell(at: position) == .empty)
    #expect(game.cell(at: position).digit == nil)
  }

  @Test func sampleHasThirtyGivens() {
    let givens = Position.all.filter { Game.sample.cell(at: $0).isGiven }

    #expect(givens.count == 30)
  }
}

struct MoveTests {
  let empty = Position(row: 0, column: 2)!  // empty in the sample
  let given = Position(row: 0, column: 0)!  // a 5 in the sample
  let three = Digit(3)!
  let four = Digit(4)!

  @Test func placesADigitInAnEmptyCell() throws {
    var game = Game.sample

    try game.place(four, at: empty)

    #expect(game.cell(at: empty) == .entry(four))
    #expect(game.cell(at: empty).digit == four)
    #expect(game.cell(at: empty).isGiven == false)
  }

  @Test func placingAgainReplacesTheDigit() throws {
    var game = Game.sample
    try game.place(four, at: empty)

    try game.place(three, at: empty)

    #expect(game.cell(at: empty) == .entry(three))
  }

  @Test func acceptsDigitsThatBreakTheRules() throws {
    var game = Game.sample

    // Row 1 already has a 5 (the given at r1c1).
    try game.place(Digit(5)!, at: empty)

    #expect(game.cell(at: empty) == .entry(Digit(5)!))
  }

  @Test func clearsAPlacedDigit() throws {
    var game = Game.sample
    try game.place(four, at: empty)

    try game.clear(at: empty)

    #expect(game.cell(at: empty) == .empty)
    #expect(game == Game.sample)
  }

  @Test func clearingAnEmptyCellDoesNothing() throws {
    var game = Game.sample

    try game.clear(at: empty)

    #expect(game == Game.sample)
  }

  @Test func refusesToChangeAGiven() {
    var game = Game.sample

    #expect(throws: MoveError.cellIsGiven) { try game.place(four, at: given) }
    #expect(throws: MoveError.cellIsGiven) { try game.clear(at: given) }

    #expect(game == Game.sample)
  }
}

struct FinishTests {
  static let solution = Grid(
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

  /// The empty cells of the sample, in row-major order.
  static let emptyCells = Position.all.filter { Game.sample.puzzle[$0] == nil }

  /// The sample with every empty cell filled from the solution except `skipping`.
  func almostSolved(skipping last: Position) throws -> Game {
    var game = Game.sample

    for position in Self.emptyCells where position != last {
      try game.place(Self.solution[position]!, at: position)
    }

    return game
  }

  @Test func boardCombinesGivensAndEntries() throws {
    var game = Game.sample
    let position = try #require(Self.emptyCells.first)

    try game.place(Digit(4)!, at: position)

    #expect(game.board[position] == Digit(4))
    #expect(game.board.filledCount == Game.sample.puzzle.filledCount + 1)
  }

  @Test func placingTheLastCorrectDigitSolvesThePuzzle() throws {
    let last = try #require(Self.emptyCells.last)
    var game = try almostSolved(skipping: last)
    #expect(game.isSolved == false)

    try game.place(Self.solution[last]!, at: last)

    #expect(game.isSolved)
  }

  @Test func aFullGridThatBreaksTheRulesIsNotSolved() throws {
    let last = try #require(Self.emptyCells.last)
    var game = try almostSolved(skipping: last)
    let wrong = try #require(Digit.all.first { $0 != Self.solution[last] })

    try game.place(wrong, at: last)

    #expect(game.board.filledCount == 81)
    #expect(game.isSolved == false)
  }

  @Test func aSolvedGameRefusesEveryMove() throws {
    let last = try #require(Self.emptyCells.last)
    var game = try almostSolved(skipping: last)
    try game.place(Self.solution[last]!, at: last)
    let solved = game

    #expect(throws: MoveError.gameIsOver) { try game.place(Digit(1)!, at: last) }
    #expect(throws: MoveError.gameIsOver) { try game.clear(at: last) }

    #expect(game == solved)
  }
}

struct NewGameTests {
  @Test(arguments: Difficulty.allCases)
  func startsOnAFreshPuzzleAtTheChosenLevel(difficulty: Difficulty) {
    var rng = SeededGenerator(seed: 11)

    let game = Game.generate(difficulty, using: &rng)

    #expect(game.difficulty == difficulty)
    #expect(game.puzzle.filledCount >= difficulty.fewestGivens)
    #expect(game.board == game.puzzle)
    #expect(Solver.countSolutions(of: game.puzzle) == 1)

    let hardest = Grader.hardestTechnique(toSolve: game.puzzle)
    #expect(hardest.map(difficulty.techniques.contains) == true)
  }

  @Test func twoGamesInARowAreDifferent() async {
    let first = await Game.generate(.medium)
    let second = await Game.generate(.medium)

    #expect(first.puzzle != second.puzzle)
  }

  @Test func harderLevelsNeedHarderTechniquesAndKeepFewerGivens() {
    let levels = Difficulty.allCases

    for (easier, harder) in zip(levels, levels.dropFirst()) {
      #expect(easier.techniques.upperBound < harder.techniques.lowerBound)
      #expect(easier.fewestGivens > harder.fewestGivens)
    }

    #expect(levels.first?.techniques.lowerBound == Technique.allCases.first)
    #expect(levels.last?.techniques.upperBound == Technique.allCases.last)
  }

  @Test func levelsHaveNames() {
    #expect(Difficulty.allCases.map(\.name) == ["Easy", "Medium", "Hard"])
  }
}

struct InProgressTests {
  let empty = Position(row: 0, column: 2)!

  @Test func anUntouchedGameIsNotInProgress() {
    #expect(Game.sample.isInProgress == false)
  }

  @Test func placingADigitPutsTheGameInProgress() throws {
    var game = Game.sample

    try game.place(Digit(4)!, at: empty)

    #expect(game.isInProgress)
  }

  @Test func clearingEveryDigitTakesItOutOfProgress() throws {
    var game = Game.sample
    try game.place(Digit(4)!, at: empty)

    try game.clear(at: empty)

    #expect(game.isInProgress == false)
  }

  @Test func aSolvedGameIsNotInProgress() throws {
    let last = try #require(FinishTests.emptyCells.last)
    var game = try FinishTests().almostSolved(skipping: last)
    #expect(game.isInProgress)

    try game.place(FinishTests.solution[last]!, at: last)

    #expect(game.isInProgress == false)
  }
}

struct NotesTests {
  let empty = Position(row: 0, column: 2)!  // empty in the sample
  let given = Position(row: 0, column: 0)!  // a 5 in the sample
  let one = Digit(1)!
  let two = Digit(2)!

  @Test func togglesNotesInAnEmptyCell() throws {
    var game = Game.sample

    try game.toggleNote(one, at: empty)
    try game.toggleNote(two, at: empty)
    try game.toggleNote(one, at: empty)

    #expect(game.notes(at: empty) == [two])
  }

  @Test func refusesANoteItsRowColumnOrBoxRulesOut() {
    var game = Game.sample
    let r2c2 = Position(row: 1, column: 1)!
    let r2c1 = Position(row: 1, column: 0)!
    let r2c5 = Position(row: 1, column: 4)!
    let r3c2 = Position(row: 2, column: 1)!
    let r7c2 = Position(row: 6, column: 1)!

    #expect(throws: MoveError.noteIsRuledOut(Digit(5)!, by: [given])) {
      try game.toggleNote(Digit(5)!, at: empty)  // 5 in its row and box
    }
    #expect(throws: MoveError.noteIsRuledOut(Digit(9)!, by: [r2c5, r3c2])) {
      try game.toggleNote(Digit(9)!, at: r2c2)  // 9 in its row, and in its column and box
    }
    #expect(throws: MoveError.noteIsRuledOut(Digit(6)!, by: [r2c1, r7c2])) {
      try game.toggleNote(Digit(6)!, at: r2c2)
    }
    #expect(game == Game.sample)
  }

  @Test func thePlayersDigitsRuleNotesOutToo() throws {
    var game = Game.sample
    let r2c2 = Position(row: 1, column: 1)!
    let four = Digit(4)!

    #expect(game.cells(rulingOut: four, at: r2c2).isEmpty)

    try game.place(four, at: empty)

    #expect(game.cells(rulingOut: four, at: r2c2) == [empty])
    #expect(throws: MoveError.noteIsRuledOut(four, by: [empty])) {
      try game.toggleNote(four, at: r2c2)
    }

    try game.clear(at: empty)
    try game.toggleNote(four, at: r2c2)

    #expect(game.notes(at: r2c2) == [four])
  }

  @Test func onlyTheRulesAreCheckedNotTheSolution() throws {
    var game = Game.sample

    try game.toggleNote(one, at: empty)  // the solution has 4 here

    #expect(game.notes(at: empty) == [one])
  }

  @Test func aNoteRuledOutLaterIsKeptAndCanBeRemoved() throws {
    var game = Game.sample
    let r2c2 = Position(row: 1, column: 1)!
    let four = Digit(4)!
    try game.toggleNote(four, at: r2c2)

    try game.place(four, at: empty)

    #expect(game.notes(at: r2c2) == [four])

    try game.toggleNote(four, at: r2c2)

    #expect(game.notes(at: r2c2).isEmpty)
    #expect(throws: MoveError.noteIsRuledOut(four, by: [empty])) {
      try game.toggleNote(four, at: r2c2)
    }
  }

  @Test func notesAreNotDigits() throws {
    var game = Game.sample

    try game.toggleNote(one, at: empty)

    #expect(game.cell(at: empty) == .empty)
    #expect(game.board == Game.sample.board)
  }

  @Test func aPlacedDigitHidesNotesAndClearingBringsThemBack() throws {
    var game = Game.sample
    try game.toggleNote(one, at: empty)
    try game.toggleNote(two, at: empty)

    try game.place(Digit(4)!, at: empty)
    #expect(game.notes(at: empty).isEmpty)

    try game.clear(at: empty)
    #expect(game.notes(at: empty) == [one, two])
  }

  @Test func notesCantChangeUnderADigit() throws {
    var game = Game.sample
    try game.place(Digit(4)!, at: empty)
    let before = game

    #expect(throws: MoveError.cellHasDigit) { try game.toggleNote(one, at: empty) }
    #expect(game == before)
  }

  @Test func clearingACellWithoutADigitRemovesItsNotes() throws {
    var game = Game.sample
    try game.toggleNote(one, at: empty)

    try game.clear(at: empty)

    #expect(game.notes(at: empty).isEmpty)
    #expect(game == Game.sample)
  }

  @Test func givensHaveNoNotes() {
    var game = Game.sample

    #expect(throws: MoveError.cellIsGiven) { try game.toggleNote(one, at: given) }
    #expect(game.notes(at: given).isEmpty)
  }

  @Test func notesAloneMeanAGameInProgress() throws {
    var game = Game.sample

    try game.toggleNote(one, at: empty)

    #expect(game.isInProgress)
  }

  @Test func aSolvedGameRefusesNotes() throws {
    let last = try #require(FinishTests.emptyCells.last)
    var game = try FinishTests().almostSolved(skipping: last)
    try game.place(FinishTests.solution[last]!, at: last)

    #expect(throws: MoveError.gameIsOver) { try game.toggleNote(one, at: last) }
  }
}

struct ConflictsTests {
  let r1c3 = Position(row: 0, column: 2)!  // empty, in a row with a given 5 at r1c1
  let r1c1 = Position(row: 0, column: 0)!

  @Test func flagsTheGivenAndThePlayersDigit() throws {
    var game = Game.sample

    try game.place(Digit(5)!, at: r1c3)

    #expect(game.conflicts == [r1c1, r1c3])  // the 5 at r2c6 isn't a peer of r1c3
  }

  @Test func clearsOnceResolved() throws {
    var game = Game.sample
    try game.place(Digit(5)!, at: r1c3)

    try game.place(Digit(4)!, at: r1c3)

    #expect(game.conflicts.isEmpty)
  }

  @Test func aWrongDigitThatBreaksNoRuleIsNotFlagged() throws {
    var game = Game.sample

    try game.place(Digit(1)!, at: r1c3)  // the solution has 4 here

    #expect(game.conflicts.isEmpty)
  }

  @Test func notesAreNeverInConflict() throws {
    var game = Game.sample

    try game.toggleNote(Digit(2)!, at: r1c3)
    try game.place(Digit(2)!, at: Position(row: 0, column: 3)!)  // rules the note out

    #expect(game.notes(at: r1c3) == [Digit(2)!])
    #expect(game.conflicts.isEmpty)
  }
}

struct HintTests {
  @Test func revealsTheRightDigitInAnEmptyCell() throws {
    var game = Game.sample
    var rng = SeededGenerator(seed: 1)

    let position = try game.revealHint(using: &rng)

    #expect(Game.sample.cell(at: position) == .empty)
    #expect(game.cell(at: position) == .entry(FinishTests.solution[position]!))
    #expect(game.board.filledCount == Game.sample.board.filledCount + 1)
  }

  @Test func theSameSeedRevealsTheSameCell() throws {
    var first = Game.sample
    var second = Game.sample
    var firstRNG = SeededGenerator(seed: 7)
    var secondRNG = SeededGenerator(seed: 7)

    try first.revealHint(using: &firstRNG)
    try second.revealHint(using: &secondRNG)

    #expect(first == second)
  }

  @Test func leavesWrongDigitsAloneWhileCellsAreEmpty() throws {
    let wrongCell = try #require(FinishTests.emptyCells.first)
    let wrong = try #require(Digit.all.first { $0 != FinishTests.solution[wrongCell] })
    var game = Game.sample
    var rng = SeededGenerator(seed: 1)
    try game.place(wrong, at: wrongCell)

    for _ in 1..<FinishTests.emptyCells.count { try game.revealHint(using: &rng) }

    #expect(game.board.filledCount == 81)
    #expect(game.cell(at: wrongCell) == .entry(wrong))
    #expect(game.isSolved == false)
  }

  @Test func correctsAWrongDigitOnceTheGridIsFull() throws {
    let wrongCell = try #require(FinishTests.emptyCells.last)
    let wrong = try #require(Digit.all.first { $0 != FinishTests.solution[wrongCell] })
    var game = try FinishTests().almostSolved(skipping: wrongCell)
    var rng = SeededGenerator(seed: 1)
    try game.place(wrong, at: wrongCell)

    let position = try game.revealHint(using: &rng)

    #expect(position == wrongCell)
    #expect(game.isSolved)
  }

  @Test func aRevealedDigitCanBeChangedOrCleared() throws {
    var game = Game.sample
    var rng = SeededGenerator(seed: 1)
    let position = try game.revealHint(using: &rng)

    try game.clear(at: position)

    #expect(game.cell(at: position) == .empty)
  }

  @Test func hidesTheNotesOfTheRevealedCell() throws {
    let last = try #require(FinishTests.emptyCells.last)
    var game = try FinishTests().almostSolved(skipping: last)
    var rng = SeededGenerator(seed: 1)
    try game.toggleNote(Digit(1)!, at: last)

    try game.revealHint(using: &rng)

    #expect(game.notes(at: last).isEmpty)
  }

  @Test func countsAsProgress() throws {
    var game = Game.sample
    var rng = SeededGenerator(seed: 1)

    try game.revealHint(using: &rng)

    #expect(game.isInProgress)
  }

  @Test func aSolvedGameRefusesHints() throws {
    let last = try #require(FinishTests.emptyCells.last)
    var game = try FinishTests().almostSolved(skipping: last)
    var rng = SeededGenerator(seed: 1)
    try game.revealHint(using: &rng)
    let solved = game

    #expect(throws: MoveError.gameIsOver) { try game.revealHint(using: &rng) }
    #expect(game == solved)
  }

  @Test func aPuzzleWithoutSolutionHasNoHint() throws {
    // Two 5s in the first row.
    let puzzle = try #require(Grid("55" + String(repeating: ".", count: 79)))
    var game = Game(puzzle: puzzle, difficulty: .easy)
    var rng = SeededGenerator(seed: 1)

    #expect(throws: MoveError.puzzleHasNoSolution) { try game.revealHint(using: &rng) }
    #expect(game.board == puzzle)
  }
}

struct ElapsedTimeTests {
  @Test func aNewGameHasSpentNoTime() {
    #expect(Game.sample.elapsed == .zero)
  }

  @Test func addsUpTheTimeSpent() {
    var game = Game.sample

    game.spend(.seconds(90))
    game.spend(.milliseconds(500))

    #expect(game.elapsed == .milliseconds(90_500))
  }

  @Test func ignoresNegativeTime() {
    var game = Game.sample
    game.spend(.seconds(10))

    game.spend(.seconds(-4))

    #expect(game.elapsed == .seconds(10))
  }

  @Test func stopsOnceSolved() throws {
    let last = try #require(FinishTests.emptyCells.last)
    var game = try FinishTests().almostSolved(skipping: last)
    game.spend(.seconds(300))
    try game.place(FinishTests.solution[last]!, at: last)

    game.spend(.seconds(60))

    #expect(game.elapsed == .seconds(300))
  }

  @Test func timeAloneIsNotProgress() {
    var game = Game.sample

    game.spend(.seconds(30))

    #expect(game.isInProgress == false)
  }
}
