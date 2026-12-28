import Foundation

/// Everything there is to learn, in reading order: chapters of lessons.
///
/// The content is data, not code: it is generated from the handbook in
/// `Content/handbook.md` and shipped with this module as `Handbook.json`.
public struct Handbook: Hashable, Codable, Sendable {
  /// The chapters, from the foundations to the most advanced techniques.
  public let chapters: [Chapter]

  /// Every lesson, in reading order.
  public var lessons: [Lesson] { chapters.flatMap(\.lessons) }

  /// The handbook shipped with the game.
  ///
  /// It is part of this module, so failing to read it is a build mistake, which any test
  /// that touches a lesson catches: hence the force unwraps.
  public static let shared: Handbook = {
    let url = Bundle.module.url(forResource: "Handbook", withExtension: "json")!
    let data = FileManager.default.contents(atPath: url.path(percentEncoded: false))!

    return decode(data)!
  }()

  /// A handbook read from JSON, or `nil` if `data` isn't one.
  static func decode(_ data: Data) -> Handbook? {
    try? JSONDecoder().decode(Handbook.self, from: data)
  }
}

/// A family of techniques: a group of lessons that go together.
public struct Chapter: Hashable, Codable, Sendable, Identifiable {
  /// A name for the chapter that never changes, like "naked-tuples".
  public let id: String

  /// The chapter's name, like "Naked tuples".
  public let title: String

  /// The chapter's lessons, in reading order.
  public let lessons: [Lesson]
}

/// A screenful of a lesson: what the player reads before moving on.
public struct Page: Hashable, Codable, Sendable {
  /// What the page is made of, from top to bottom.
  public let blocks: [Block]

  /// A page made of `blocks`.
  public init(blocks: [Block]) {
    self.blocks = blocks
  }
}

/// One piece of a page.
///
/// Paragraphs, list items and table cells may hold inline Markdown (`**bold**`,
/// `*italic*`); ``Block/plain(_:)`` removes it for front ends that can't show it.
public enum Block: Hashable, Codable, Sendable {
  /// Running text.
  case paragraph(String)

  /// Text whose spacing matters, like a diagram: to be shown as is, in a fixed-width font.
  case code(String)

  /// A list of items, numbered if `ordered`.
  case list([String], ordered: Bool)

  /// A table, row by row; the first row holds the column titles.
  case table([[String]])

  /// `text` without its inline Markdown marks.
  public static func plain(_ text: String) -> String {
    text.replacing("**", with: "").replacing("*", with: "").replacing("`", with: "")
  }
}
