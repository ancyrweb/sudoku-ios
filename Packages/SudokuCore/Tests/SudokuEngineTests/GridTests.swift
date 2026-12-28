import Foundation
import Testing

@testable import SudokuEngine

struct GridTests {
  @Test func parsesDigitsDotsAndZeros() throws {
    let grid = try #require(Grid("1.0" + String(repeating: ".", count: 78)))

    #expect(grid[try #require(Position(index: 0))] == Digit(1))
    #expect(grid[try #require(Position(index: 1))] == nil)
    #expect(grid[try #require(Position(index: 2))] == nil)
    #expect(grid.filledCount == 1)
  }

  @Test func ignoresWhitespace() {
    let rows = Array(repeating: ".........", count: 9).joined(separator: "\n")

    #expect(Grid(rows) == Grid())
  }

  @Test func rejectsWrongLengthOrCharacters() {
    #expect(Grid(String(repeating: ".", count: 80)) == nil)
    #expect(Grid(String(repeating: ".", count: 82)) == nil)
    #expect(Grid("x" + String(repeating: ".", count: 80)) == nil)
  }

  @Test func descriptionRoundTrips() throws {
    let text = """
      53..7....
      6..195...
      .98....6.
      8...6...3
      4..8.3..1
      7...2...6
      .6....28.
      ...419..5
      ....8..79
      """

    let grid = try #require(Grid(text))

    #expect(grid.description == text)
    #expect(Grid(grid.description) == grid)
  }

  @Test func subscriptSetsAndClears() throws {
    var grid = Grid()
    let position = try #require(Position(row: 4, column: 7))

    grid[position] = Digit(6)
    #expect(grid[position] == Digit(6))

    grid[position] = nil
    #expect(grid == Grid())
  }
}

struct GridCodingTests {
  @Test func encodesAsOneLineOfText() throws {
    let data = try JSONEncoder().encode(Sample.puzzle)

    #expect(String(decoding: data, as: UTF8.self) == "\"\(Sample.puzzle.compactDescription)\"")
    #expect(Sample.puzzle.compactDescription.hasPrefix("53..7....6..195..."))
  }

  @Test func roundTrips() throws {
    let data = try JSONEncoder().encode(Sample.puzzle)

    #expect(try JSONDecoder().decode(Grid.self, from: data) == Sample.puzzle)
  }

  @Test func rejectsTextThatIsNotAGrid() {
    let data = Data("\"53..7\"".utf8)

    #expect(throws: DecodingError.self) { try JSONDecoder().decode(Grid.self, from: data) }
  }
}
