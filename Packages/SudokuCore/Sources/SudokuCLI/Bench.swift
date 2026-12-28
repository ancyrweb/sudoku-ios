import SudokuEngine
import SudokuGame

/// Times the generator, to check that a new puzzle is ready in about a second.
enum Bench {
  /// Generates `count` puzzles per level and describes the timings and givens.
  static func run(count: Int, using rng: inout some RandomNumberGenerator) -> String {
    var lines = ["level   puzzles  avg ms  max ms  givens (min/avg/max)"]

    for level in Difficulty.allCases {
      var durations: [Duration] = []
      var reached: [Int] = []

      for _ in 0..<count {
        let clock = ContinuousClock()
        var game: Game?

        durations.append(clock.measure { game = Game.generate(level, using: &rng) })
        reached.append(game!.puzzle.filledCount)
      }

      lines.append(row(level: level, durations: durations, reached: reached))
    }

    return lines.joined(separator: "\n")
  }

  private static func row(level: Difficulty, durations: [Duration], reached: [Int]) -> String {
    let milliseconds = durations.map {
      Double($0.components.attoseconds) / 1e15 + Double($0.components.seconds) * 1000
    }
    let average = milliseconds.reduce(0, +) / Double(milliseconds.count)
    let averageReached = Double(reached.reduce(0, +)) / Double(reached.count)

    return [
      level.name.padding(toLength: 6),
      pad(reached.count, 9),
      pad(average.formatted(decimals: 1), 8),
      pad(milliseconds.max()!.formatted(decimals: 1), 8),
      "  \(reached.min()!)/\(averageReached.formatted(decimals: 1))/\(reached.max()!)",
    ].joined()
  }

  /// Right-aligns `value` in `width` characters.
  private static func pad(_ value: some CustomStringConvertible, _ width: Int) -> String {
    let text = value.description

    return String(repeating: " ", count: max(0, width - text.count)) + text
  }
}

extension String {
  /// The text left-aligned in `length` characters, without Foundation.
  fileprivate func padding(toLength length: Int) -> String {
    self + String(repeating: " ", count: max(0, length - count))
  }
}

extension Double {
  /// The value with `decimals` digits after the point, without Foundation.
  fileprivate func formatted(decimals: Int) -> String {
    var factor = 1.0
    for _ in 0..<decimals { factor *= 10 }

    let scaled = Int((self * factor).rounded())
    let whole = scaled / Int(factor)
    let fraction = String(abs(scaled) % Int(factor))

    return "\(whole)." + String(repeating: "0", count: decimals - fraction.count) + fraction
  }
}
