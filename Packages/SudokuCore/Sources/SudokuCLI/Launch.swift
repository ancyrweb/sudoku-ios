/// What the CLI was asked to do, from its command-line arguments.
enum Launch: Equatable {
  /// `sudoku [--seed N]`: play a generated puzzle. The same seed gives the same puzzle.
  case play(seed: UInt64?)

  /// `sudoku bench [--count N]`: time the generator, `N` puzzles per target.
  case bench(count: Int)

  /// How to call the CLI, shown when the arguments don't make sense.
  static let usage = """
    Usage:
      sudoku [--seed N]          play a generated puzzle (same seed, same puzzle)
      sudoku bench [--count N]   time the generator, N puzzles per target (default 20)
    """

  /// Parses the arguments, without the program name.
  ///
  /// Returns `nil` if they don't make sense.
  init?(arguments: [String]) {
    switch arguments.first {
    case nil:
      self = .play(seed: nil)

    case "--seed":
      guard arguments.count == 2, let seed = UInt64(arguments[1]) else { return nil }

      self = .play(seed: seed)

    case "bench":
      switch arguments.count {
      case 1:
        self = .bench(count: 20)

      case 3 where arguments[1] == "--count":
        guard let count = Int(arguments[2]), count > 0 else { return nil }

        self = .bench(count: count)

      default:
        return nil
      }

    default:
      return nil
    }
  }
}
