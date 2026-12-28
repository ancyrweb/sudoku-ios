import Foundation
import SudokuGame

/// Keeps the saved game in a file on this device.
public struct FileGameStore: GameStore {
  /// The file the game is saved in.
  public let url: URL

  /// Saves to `url`.
  ///
  /// Its folder is created on the first save if needed.
  public init(url: URL) {
    self.url = url
  }

  /// A store in this app's Application Support folder, the usual place for app data.
  public static func applicationSupport(fileName: String = "game.json") -> FileGameStore {
    let folder = URL.applicationSupportDirectory.appending(component: "Sudoku")

    return FileGameStore(url: folder.appending(component: fileName))
  }

  /// The file's bytes, or `nil` if there is no file yet.
  public func read() throws -> Data? {
    guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else {
      return nil
    }

    return try Data(contentsOf: url)
  }

  /// Writes atomically, so a save interrupted by the app being killed never leaves a
  /// half-written file.
  public func write(_ data: Data) throws {
    try FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(), withIntermediateDirectories: true)

    try data.write(to: url, options: .atomic)
  }

  /// Removes the file, if there is one.
  public func delete() throws {
    guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else {
      return
    }

    try FileManager.default.removeItem(at: url)
  }
}
