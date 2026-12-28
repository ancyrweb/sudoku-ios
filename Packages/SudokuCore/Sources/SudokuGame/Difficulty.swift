/// How hard a game is, chosen by the player when starting it.
///
/// For now a level is only a number of givens: fewer givens, harder puzzle. Grading by
/// solving technique comes after the MVP.
public enum Difficulty: String, CaseIterable, Hashable, Codable, Sendable {
  case easy
  case medium
  case hard

  /// How many givens a puzzle at this level starts with (a target, to tune by playing).
  public var givens: Int {
    switch self {
    case .easy: 40
    case .medium: 33
    case .hard: 27
    }
  }

  /// The level's name, capitalised, like "Medium".
  public var name: String {
    rawValue.prefix(1).uppercased() + rawValue.dropFirst()
  }
}
