import Foundation
import Testing

@testable import SudokuStorage

struct FileGameStoreTests {
  /// A store in a fresh temporary folder, one level down so creating it is tested too.
  func makeStore() -> FileGameStore {
    let folder = URL.temporaryDirectory.appending(component: "sudoku-tests-\(UUID().uuidString)")

    return FileGameStore(url: folder.appending(components: "nested", "game.json"))
  }

  @Test func readsNothingBeforeTheFirstSave() throws {
    #expect(try makeStore().read() == nil)
  }

  @Test func writesThenReadsTheSameBytes() throws {
    let store = makeStore()
    let data = Data("saved".utf8)

    try store.write(data)

    #expect(try store.read() == data)
  }

  @Test func deletesTheFileAndToleratesNoFile() throws {
    let store = makeStore()
    try store.write(Data("saved".utf8))

    try store.delete()
    try store.delete()

    #expect(try store.read() == nil)
  }

  @Test func keepsTheAppsFileInApplicationSupport() {
    let store = FileGameStore.applicationSupport()

    #expect(store.url.lastPathComponent == "game.json")
    #expect(store.url.deletingLastPathComponent().lastPathComponent == "Sudoku")
  }
}
