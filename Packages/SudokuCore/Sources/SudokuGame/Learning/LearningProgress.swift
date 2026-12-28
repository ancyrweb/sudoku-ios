import Foundation

/// Which lessons the player has learnt, and how well.
///
/// A lesson is learnt once the player has gone through it to the end. Following it again
/// only adds to its record.
public struct LearningProgress: Hashable, Codable, Sendable {
  /// What is remembered about one lesson the player has completed.
  public struct Record: Hashable, Codable, Sendable {
    /// How many times the player went through the lesson to the end.
    public fileprivate(set) var completions: Int

    /// The fewest mistakes they made in one go.
    public fileprivate(set) var fewestMistakes: Int

    /// The record in words, like "Completed 3 times, at best with 1 mistake".
    public var summary: String {
      let mistakes =
        switch fewestMistakes {
        case 0: "no mistakes"
        case 1: "1 mistake"
        default: "\(fewestMistakes) mistakes"
        }

      return completions == 1
        ? "Completed once, with \(mistakes)"
        : "Completed \(completions) times, at best with \(mistakes)"
    }

    /// The record of a lesson without practice, like "Read 3 times".
    public var readings: String {
      completions == 1 ? "Read once" : "Read \(completions) times"
    }
  }

  /// The records, by ``Lesson/id``.
  private var records: [String: Record] = [:]

  /// The progress of a player who hasn't learnt anything yet.
  public init() {}

  /// What is remembered about `lesson`, or `nil` if the player hasn't completed it.
  public func record(for lesson: Lesson) -> Record? {
    records[lesson.id]
  }

  /// Whether the player has completed `lesson` at least once.
  public func hasLearnt(_ lesson: Lesson) -> Bool {
    records[lesson.id] != nil
  }

  /// Where the player stands on `lesson`, in words.
  ///
  /// "Not learnt yet", or its record: how often it was read, with the fewest mistakes
  /// if it has practice.
  public func status(of lesson: Lesson) -> String {
    guard let record = records[lesson.id] else { return "Not learnt yet" }

    return lesson.practice == nil ? record.readings : record.summary
  }

  /// The lessons the player has learnt, in the order of ``Lesson/all``.
  public var learntLessons: [Lesson] {
    Lesson.all.filter(hasLearnt)
  }

  /// Remembers that the player completed the lesson of `session`.
  ///
  /// Returns whether it did: a session that isn't complete is ignored. Record each
  /// completed session once.
  @discardableResult
  public mutating func record(_ session: LessonSession) -> Bool {
    guard session.isComplete else { return false }

    let previous = records[session.lesson.id]

    records[session.lesson.id] = Record(
      completions: (previous?.completions ?? 0) + 1,
      fewestMistakes: min(previous?.fewestMistakes ?? session.mistakes, session.mistakes))

    return true
  }
}

/// Keeps the player's learning progress across sessions.
///
/// It goes through the same port as saved games (``GameStore``, which only moves bytes),
/// in a store of its own.
public struct SavedLearning: Sendable {
  /// The format written today.
  ///
  /// Saves in any other format are treated as unreadable.
  public static let formatVersion = 1

  private let store: any GameStore

  /// Keeps the progress in `store`.
  public init(store: any GameStore) {
    self.store = store
  }

  /// The saved progress, or an empty one if there is none.
  ///
  /// A save that can't be read (damaged, or from another format) is deleted, so it never
  /// gets in the way again: the player starts from nothing learnt.
  public func load() -> LearningProgress {
    guard let data = try? store.read() else {
      try? store.delete()  // nothing there, or the store itself failed: start clean
      return LearningProgress()
    }

    guard let file = try? JSONDecoder().decode(LearningFile.self, from: data),
      file.version == Self.formatVersion
    else {
      try? store.delete()
      return LearningProgress()
    }

    return file.progress
  }

  /// Saves `progress`, replacing the previous save.
  public func save(_ progress: LearningProgress) throws {
    let file = LearningFile(version: Self.formatVersion, progress: progress)
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    try store.write(encoder.encode(file))
  }
}

/// What is written to the store: the progress, tagged with the format it was written in.
private struct LearningFile: Codable {
  var version: Int
  var progress: LearningProgress
}
