import SudokuEngine
import Testing

@testable import SudokuGame

struct HighlightsTests {
  let r1c1 = Position(row: 0, column: 0)!  // a given 5 in the sample
  let r1c3 = Position(row: 0, column: 2)!  // empty
  let five = Digit(5)!

  /// Where the sample holds a 5, apart from r1c1.
  var otherFives: Set<Position> {
    Set(Position.all.filter { $0 != r1c1 && Game.sample.puzzle[$0] == five })
  }

  @Test func nothingStandsOutWithoutFocus() {
    let highlights = Game.sample.highlights(focus: nil)

    #expect(highlights.digit == nil)
    #expect(Position.all.allSatisfy { highlights.isPeer($0) == false })
    #expect(Position.all.allSatisfy { highlights.holdsDigit($0) == false })
  }

  @Test func peersOfTheFocusedCellStandOut() {
    let highlights = Game.sample.highlights(focus: r1c3)

    #expect(Position.all.filter(highlights.isPeer).count == 20)
    #expect(highlights.isPeer(r1c3) == false)
  }

  @Test func focusingAGivenSpotsItsDigitEverywhere() {
    let highlights = Game.sample.highlights(focus: r1c1)

    #expect(highlights.digit == five)
    #expect(Set(Position.all.filter(highlights.holdsDigit)) == otherFives)
    #expect(otherFives == [Position(row: 1, column: 5)!, Position(row: 7, column: 8)!])
    #expect(highlights.emphasizes(note: five))
    #expect(highlights.emphasizes(note: Digit(4)!) == false)
  }

  @Test func focusingAnEmptyCellHighlightsNoDigit() {
    let highlights = Game.sample.highlights(focus: r1c3)

    #expect(highlights.digit == nil)
    #expect(Position.all.allSatisfy { highlights.holdsDigit($0) == false })
    #expect(highlights.emphasizes(note: five) == false)
  }

  @Test func followsThePlayersDigitAsItChanges() throws {
    var game = Game.sample
    try game.place(five, at: r1c3)

    #expect(game.highlights(focus: r1c3).digit == five)
    #expect(game.highlights(focus: r1c1).holdsDigit(r1c3))

    try game.place(Digit(4)!, at: r1c3)
    #expect(game.highlights(focus: r1c1).holdsDigit(r1c3) == false)

    try game.clear(at: r1c3)
    #expect(game.highlights(focus: r1c3).digit == nil)
  }
}
