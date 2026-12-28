/// A way of making progress on a puzzle by logic alone, from the simplest to the hardest.
///
/// The order is the difficulty order: a puzzle is as hard as the hardest technique it
/// needs.
public enum Technique: Int, CaseIterable, Comparable, Hashable, Sendable {
  /// A cell has a single candidate left.
  case nakedSingle

  /// A digit has a single place left in a row, column or box.
  case hiddenSingle

  /// A digit's places in a box all lie on one line, so it leaves the rest of that line.
  case pointing

  /// A digit's places on a line all lie in one box, so it leaves the rest of that box.
  case boxLineReduction

  /// Two cells of a unit share the same two candidates, which leave the unit's other cells.
  case nakedPair

  /// Two digits have the same two places in a unit, so those cells hold nothing else.
  case hiddenPair

  /// Three cells of a unit hold only three candidates between them.
  case nakedTriple

  /// Three digits have only three places between them in a unit.
  case hiddenTriple

  /// A digit has the same two places in two rows (or columns), which rules it out of the
  /// rest of those two columns (or rows).
  case xWing

  /// Orders techniques from the simplest to the hardest.
  public static func < (lhs: Technique, rhs: Technique) -> Bool {
    lhs.rawValue < rhs.rawValue
  }

  /// The technique's usual name, like "hidden single".
  public var name: String {
    switch self {
    case .nakedSingle: "naked single"
    case .hiddenSingle: "hidden single"
    case .pointing: "pointing"
    case .boxLineReduction: "box/line reduction"
    case .nakedPair: "naked pair"
    case .hiddenPair: "hidden pair"
    case .nakedTriple: "naked triple"
    case .hiddenTriple: "hidden triple"
    case .xWing: "X-Wing"
    }
  }
}
