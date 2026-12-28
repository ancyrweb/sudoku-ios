/// A set of digits 1–9, such as a cell's notes or candidates.
///
/// Stored as nine bits, so copying and combining sets is cheap.
public struct DigitSet: Hashable, Sendable, Sequence, ExpressibleByArrayLiteral {
  /// Bit `d` is set when digit `d` is in the set (bit 0 is unused).
  public private(set) var bits: UInt16

  /// The empty set.
  public init() {
    bits = 0
  }

  /// A set holding `digits`.
  public init(_ digits: some Sequence<Digit>) {
    bits = 0

    for digit in digits { insert(digit) }
  }

  /// A set holding the listed digits.
  public init(arrayLiteral digits: Digit...) {
    self.init(digits)
  }

  /// All nine digits.
  public static let all = DigitSet(Digit.all)

  /// Whether the set holds no digit.
  public var isEmpty: Bool { bits == 0 }

  /// How many digits the set holds.
  public var count: Int { bits.nonzeroBitCount }

  /// Whether `digit` is in the set.
  public func contains(_ digit: Digit) -> Bool {
    bits & Self.bit(digit) != 0
  }

  /// Adds `digit`.
  public mutating func insert(_ digit: Digit) {
    bits |= Self.bit(digit)
  }

  /// Removes `digit`.
  public mutating func remove(_ digit: Digit) {
    bits &= ~Self.bit(digit)
  }

  /// Adds `digit` if it's missing, removes it otherwise.
  public mutating func toggle(_ digit: Digit) {
    bits ^= Self.bit(digit)
  }

  /// The digits in either set.
  public func union(_ other: DigitSet) -> DigitSet {
    DigitSet(bits: bits | other.bits)
  }

  /// The digits in both sets.
  public func intersection(_ other: DigitSet) -> DigitSet {
    DigitSet(bits: bits & other.bits)
  }

  /// The digits in this set but not in `other`.
  public func subtracting(_ other: DigitSet) -> DigitSet {
    DigitSet(bits: bits & ~other.bits)
  }

  /// The digits in increasing order.
  public func makeIterator() -> IndexingIterator<[Digit]> {
    Digit.all.filter(contains).makeIterator()
  }

  /// A set from its raw bits (bit `d` for digit `d`), for fast scans inside the engine.
  init(bits: UInt16) {
    self.bits = bits & 0b11_1111_1110
  }

  private static func bit(_ digit: Digit) -> UInt16 { 1 << digit.rawValue }
}

extension DigitSet: CustomStringConvertible, Codable {
  /// The digits in order, run together, like "125"; empty for the empty set.
  public var description: String {
    map(\.description).joined()
  }

  /// Encoded as its ``description``, like "125".
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(description)
  }

  /// Decodes digits written like "125", rejecting any other character.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    let text = try container.decode(String.self)
    let digits = text.map { character in character.wholeNumberValue.flatMap { Digit($0) } }

    guard digits.allSatisfy({ $0 != nil }) else {
      throw DecodingError.dataCorruptedError(
        in: container, debugDescription: "Not a set of digits: \(text)")
    }

    self.init(digits.compactMap { $0 })
  }
}
