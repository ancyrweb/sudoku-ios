import SudokuGame

/// What the CLI was asked to do, from its command-line arguments.
enum Launch: Equatable {
  /// `sudoku`: pick up the saved game, or start an Easy one if there is none.
  case resume

  /// `sudoku --level L [--seed N]` or `sudoku --seed N`: start a new game (Easy unless
  /// told otherwise), replacing the saved one. The same seed gives the same puzzle.
  case play(Difficulty, seed: UInt64?)

  /// `sudoku bench [--count N]`: time the generator, `N` puzzles per level.
  case bench(count: Int)

  /// `sudoku learn [--seed N]`: follow the lesson on naked singles. The same seed gives
  /// the same boards.
  case learn(seed: UInt64?)

  /// How to call the CLI, shown when the arguments don't make sense.
  static let usage = """
    Usage:
      sudoku                          resume the saved game, or start an easy one
      sudoku [--level L] [--seed N]   start a new game, replacing the saved one: easy
                                      (default), medium or hard; the same seed gives
                                      the same puzzle
      sudoku learn [--seed N]         learn a solving technique: the naked single
      sudoku bench [--count N]        time the generator, N puzzles per level
                                      (default 20)
    """

  /// Parses the arguments, without the program name.
  ///
  /// Returns `nil` if they don't make sense.
  init?(arguments: [String]) {
    if arguments.first == "bench" {
      guard let launch = Self.bench(Array(arguments.dropFirst())) else { return nil }

      self = launch
    } else if arguments.first == "learn" {
      guard let launch = Self.learn(Array(arguments.dropFirst())) else { return nil }

      self = launch
    } else if arguments.isEmpty {
      self = .resume
    } else {
      guard let launch = Self.play(arguments) else { return nil }

      self = launch
    }
  }

  private static func bench(_ options: [String]) -> Launch? {
    switch options.count {
    case 0:
      return .bench(count: 20)

    case 2 where options[0] == "--count":
      guard let count = Int(options[1]), count > 0 else { return nil }

      return .bench(count: count)

    default:
      return nil
    }
  }

  private static func learn(_ options: [String]) -> Launch? {
    switch options.count {
    case 0:
      return .learn(seed: nil)

    case 2 where options[0] == "--seed":
      guard let seed = UInt64(options[1]) else { return nil }

      return .learn(seed: seed)

    default:
      return nil
    }
  }

  /// `--level` and `--seed`, each at most once, in any order.
  private static func play(_ options: [String]) -> Launch? {
    var difficulty: Difficulty?
    var seed: UInt64?
    var remaining = ArraySlice(options)

    while let option = remaining.popFirst() {
      guard let value = remaining.popFirst() else { return nil }

      switch option {
      case "--level" where difficulty == nil:
        guard let level = Difficulty(rawValue: value) else { return nil }

        difficulty = level

      case "--seed" where seed == nil:
        guard let number = UInt64(value) else { return nil }

        seed = number

      default:
        return nil
      }
    }

    return .play(difficulty ?? .easy, seed: seed)
  }
}
