/// A Sudoku digit, always in 1...9.
public struct Digit: RawRepresentable, Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public let rawValue: Int

    /// Returns `nil` unless `rawValue` is in 1...9.
    public init?(rawValue: Int) {
        guard (1...9).contains(rawValue) else { return nil }
        self.rawValue = rawValue
    }

    /// Returns `nil` unless `value` is in 1...9.
    public init?(_ value: Int) {
        self.init(rawValue: value)
    }

    /// The nine digits, in order.
    public static let all: [Digit] = (1...9).map { Digit(rawValue: $0)! }

    public static func < (lhs: Digit, rhs: Digit) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var description: String { String(rawValue) }
}
