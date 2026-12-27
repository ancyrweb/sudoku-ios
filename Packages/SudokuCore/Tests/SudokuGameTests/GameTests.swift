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
