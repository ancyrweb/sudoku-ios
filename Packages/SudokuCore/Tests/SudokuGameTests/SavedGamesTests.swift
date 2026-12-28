import Foundation
import SudokuEngine
import Synchronization
import Testing

@testable import SudokuGame

/// A store in memory, which can also be told to fail.
final class MemoryStore: GameStore {
  private let data: Mutex<Data?>
  private let failsToRead: Bool

  init(_ data: Data? = nil, failsToRead: Bool = false) {
    self.data = Mutex(data)
    self.failsToRead = failsToRead
  }

  var contents: Data? { data.withLock { $0 } }

  func read() throws -> Data? {
    if failsToRead { throw CocoaError(.fileReadUnknown) }

    return data.withLock { $0 }
  }

  func write(_ newData: Data) throws {
    data.withLock { $0 = newData }
  }

  func delete() throws {
    data.withLock { $0 = nil }
  }
}

struct GameCodingTests {
  @Test func roundTripsPuzzleLevelAndEntries() throws {
    var game = Game.sample
    try game.place(Digit(4)!, at: Position(row: 0, column: 2)!)

    let data = try JSONEncoder().encode(game)

    #expect(try JSONDecoder().decode(Game.self, from: data) == game)
  }

  @Test func roundTripsNotesWrittenOnlyWhereThereAreSome() throws {
    var game = Game.sample
    let r1c3 = Position(row: 0, column: 2)!
    try game.toggleNote(Digit(1)!, at: r1c3)
    try game.toggleNote(Digit(2)!, at: r1c3)

    let data = try JSONEncoder().encode(game)
    let text = String(decoding: data, as: UTF8.self)

    #expect(text.contains(#""notes":{"r1c3":"12"}"#))
    #expect(try JSONDecoder().decode(Game.self, from: data) == game)
  }

  @Test func roundTripsTheTimeSpentInMilliseconds() throws {
    var game = Game.sample
    game.spend(.milliseconds(125_250))

    let data = try JSONEncoder().encode(game)
    let text = String(decoding: data, as: UTF8.self)

    #expect(text.contains(#""elapsedMilliseconds":125250"#))
    #expect(try JSONDecoder().decode(Game.self, from: data) == game)
  }

  @Test func rejectsANegativeTime() throws {
    let puzzle = Game.sample.puzzle.compactDescription
    let entries = String(repeating: ".", count: 81)
    let json =
      #"{"puzzle":"\#(puzzle)","difficulty":"medium","entries":"\#(entries)","elapsedMilliseconds":-1}"#

    #expect(throws: DecodingError.self) {
      try JSONDecoder().decode(Game.self, from: Data(json.utf8))
    }
  }

  // Also a game saved before the time spent was kept: it resumes at zero.
  @Test func readsGamesSavedBeforeNotesExisted() throws {
    let puzzle = Game.sample.puzzle.compactDescription
    let entries = String(repeating: ".", count: 81)
    let json = #"{"puzzle":"\#(puzzle)","difficulty":"medium","entries":"\#(entries)"}"#

    let game = try JSONDecoder().decode(Game.self, from: Data(json.utf8))

    #expect(game == .sample)
  }

  @Test(arguments: ["r1c1", "nowhere"])
  func rejectsNotesOnAGivenOrNoCell(cell: String) throws {
    let puzzle = Game.sample.puzzle.compactDescription
    let entries = String(repeating: ".", count: 81)
    let json =
      #"{"puzzle":"\#(puzzle)","difficulty":"medium","entries":"\#(entries)","notes":{"\#(cell)":"12"}}"#

    #expect(throws: DecodingError.self) {
      try JSONDecoder().decode(Game.self, from: Data(json.utf8))
    }
  }

  @Test func rejectsADigitPlacedOnAGiven() throws {
    let puzzle = Game.sample.puzzle.compactDescription
    let entries = "9" + String(repeating: ".", count: 80)  // r1c1 is a given
    let json = #"{"puzzle":"\#(puzzle)","difficulty":"medium","entries":"\#(entries)"}"#

    #expect(throws: DecodingError.self) {
      try JSONDecoder().decode(Game.self, from: Data(json.utf8))
    }
  }
}

struct SavedGamesTests {
  let empty = Position(row: 0, column: 2)!

  @Test func nothingSavedMeansNothingToLoad() {
    let saved = SavedGames(store: MemoryStore())

    #expect(saved.load() == nil)
  }

  @Test func resumesTheSavedGameExactly() throws {
    let saved = SavedGames(store: MemoryStore())
    var game = Game.sample
    try game.place(Digit(4)!, at: empty)

    try saved.save(game)

    #expect(saved.load() == game)
  }

  @Test func eachSaveReplacesTheLastOne() throws {
    let saved = SavedGames(store: MemoryStore())
    var game = Game.sample
    try saved.save(game)

    try game.place(Digit(4)!, at: empty)
    try saved.save(game)

    #expect(saved.load() == game)
  }

  @Test func startsANewEasyGameWhenThereIsNothingToResume() async {
    let game = await SavedGames(store: MemoryStore()).resume()

    #expect(game.difficulty == .easy)
    #expect(game.isInProgress == false)
  }

  @Test func resumeReturnsTheSavedGame() async throws {
    let saved = SavedGames(store: MemoryStore())
    try saved.save(.sample)

    #expect(await saved.resume() == .sample)
  }

  @Test(arguments: [
    "not json at all",
    #"{"version": 1, "game": {"puzzle": "53..7"}}"#,
    #"{"version": 99, "game": null}"#,
  ])
  func dropsASaveThatCantBeRead(contents: String) async {
    let store = MemoryStore(Data(contents.utf8))
    let saved = SavedGames(store: store)

    #expect(saved.load() == nil)
    #expect(store.contents == nil)  // deleted, so it never gets in the way again
    #expect(await saved.resume().difficulty == .easy)
  }

  @Test func dropsASaveFromAnotherFormatVersion() throws {
    let store = MemoryStore()
    try SavedGames(store: store).save(.sample)
    let text = String(decoding: store.contents!, as: UTF8.self)
    let future = text.replacingOccurrences(of: #""version" : 1"#, with: #""version" : 2"#)
    try store.write(Data(future.utf8))

    #expect(SavedGames(store: store).load() == nil)
  }

  @Test func treatsAFailingStoreAsNothingToResume() {
    let saved = SavedGames(store: MemoryStore(Data("x".utf8), failsToRead: true))

    #expect(saved.load() == nil)
  }
}
