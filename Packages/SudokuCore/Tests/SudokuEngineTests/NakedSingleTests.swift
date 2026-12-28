import SudokuEngine
import Testing

/// r1c1 is empty and sees 2 3 4 in its row, 5 6 7 in its column and 8 9 in its box.
private let corner = Grid(
  """
  .234.....
  .8.......
  ..9......
  5........
  6........
  7........
  .........
  .........
  .........
  """)!

private func cell(_ name: String) -> Position { Position(playerNotation: name)! }

private func digits(_ values: Int...) -> DigitSet { DigitSet(values.map { Digit($0)! }) }

/// The puzzle of `Game.sample`, where r5c5 can only be 5.
private let sample = Grid(
  "53..7....6..195....98....6.8...6...34..8.3..17...2...6.6....28....419..5....8..79")!

struct NakedSingleTests {
  @Test func findsTheOnlyDigitLeftAndWhereTheOthersAre() throws {
    let single = try #require(NakedSingle(at: cell("r1c1"), in: corner))

    #expect(single.position == cell("r1c1"))
    #expect(single.digit == Digit(1))
    #expect(single.rowDigits == digits(2, 3, 4))
    #expect(single.columnDigits == digits(5, 6, 7))
    #expect(single.boxDigits == digits(8, 9))
  }

  @Test func countsADigitOnceEvenWhenSeenTwice() throws {
    let single = try #require(NakedSingle(at: cell("r5c5"), in: sample))

    #expect(single.digit == Digit(5))
    #expect(single.rowDigits == digits(1, 3, 4, 8))
    #expect(single.columnDigits == digits(2, 6, 7, 9))  // 1 and 8 are in the row already
    #expect(single.boxDigits.isEmpty)  // 2 3 6 8 are all on the row or column
  }

  @Test func aCellWithSeveralCandidatesIsNotOne() {
    #expect(NakedSingle(at: cell("r1c3"), in: sample) == nil)
    #expect(NakedSingle(at: cell("r9c9"), in: corner) == nil)
  }

  @Test func aFilledCellIsNotOne() {
    #expect(NakedSingle(at: cell("r1c2"), in: corner) == nil)
  }

  @Test func listsEveryOneInRowMajorOrder() {
    let all = NakedSingle.all(in: sample)

    #expect(all.contains { $0.position == cell("r5c5") })
    #expect(all.map(\.position.index) == all.map(\.position.index).sorted())
    #expect(all.allSatisfy { sample.candidates(at: $0.position) == [$0.digit] })
    #expect(NakedSingle.all(in: corner).map(\.position) == [cell("r1c1")])
  }
}

struct CandidatesTests {
  @Test func areTheDigitsNoPeerHolds() {
    #expect(sample.candidates(at: cell("r1c3")) == digits(1, 2, 4))
    #expect(Grid().candidates(at: cell("r1c1")) == DigitSet.all)
  }

  @Test func aFilledCellHasNone() {
    #expect(sample.candidates(at: cell("r1c1")).isEmpty)
  }
}
