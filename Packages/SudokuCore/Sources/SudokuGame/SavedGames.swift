import Foundation

/// Where the current game is kept between sessions: a port, implemented by front ends'
/// storage (a file, memory in tests, …).
///
/// It only moves bytes. What they mean, and what to do when they can't be read, is
/// decided by ``SavedGames``.
public protocol GameStore: Sendable {
  /// The saved bytes, or `nil` if nothing was saved.
  func read() throws -> Data?

  /// Replaces whatever was saved with `data`.
  func write(_ data: Data) throws

  /// Forgets whatever was saved.
  func delete() throws
}

/// Keeps the current game across sessions, so the player can pick up where they left off.
public struct SavedGames: Sendable {
  /// The format written today.
  ///
  /// Saves in any other format are treated as unreadable.
  public static let formatVersion = 1

  private let store: any GameStore

  /// Keeps games in `store`.
  public init(store: any GameStore) {
    self.store = store
  }

  /// The saved game, or `nil` if there is none.
  ///
  /// A save that can't be read (damaged, or from another format) is deleted, so it
  /// never gets in the way again.
  public func load() -> Game? {
    let data: Data?

    do {
      data = try store.read()
    } catch {
      try? store.delete()  // the store itself failed: start clean
      return nil
    }

    guard let data else { return nil }

    guard let file = try? JSONDecoder().decode(SaveFile.self, from: data),
      file.version == Self.formatVersion
    else {
      try? store.delete()
      return nil
    }

    return file.game
  }

  /// The game to play when the player comes back: the saved one, or a new Easy game if
  /// there is nothing (or nothing readable) to resume.
  public func resume() async -> Game {
    if let game = load() { return game }

    return await Game.generate(.easy)
  }

  /// Saves `game`, replacing the previous save.
  ///
  /// Call it after every change.
  public func save(_ game: Game) throws {
    let file = SaveFile(version: Self.formatVersion, game: game)
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    try store.write(encoder.encode(file))
  }
}

/// What is written to the store: the game, tagged with the format it was written in.
private struct SaveFile: Codable {
  var version: Int
  var game: Game
}
