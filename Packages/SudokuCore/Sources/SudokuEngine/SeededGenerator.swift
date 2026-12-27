/// A small, fast random number generator that always produces the same sequence for the
/// same seed (SplitMix64).
///
/// Used to make puzzle generation reproducible in tests and from the CLI. Not suitable
/// for anything security related.
public struct SeededGenerator: RandomNumberGenerator, Sendable {
  private var state: UInt64

  /// Creates a generator whose sequence is fully determined by `seed`.
  public init(seed: UInt64) {
    state = seed
  }

  /// Returns the next value in the sequence.
  public mutating func next() -> UInt64 {
    state &+= 0x9E37_79B9_7F4A_7C15

    var value = state
    value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
    value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB

    return value ^ (value >> 31)
  }
}
