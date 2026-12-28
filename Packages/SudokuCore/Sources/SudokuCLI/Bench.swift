import SudokuEngine
import SudokuGame

/// Times the generator, to check that a new puzzle is ready in about a second.
enum Bench {
  /// The targets worth watching: the givens of each level.
  static let targets = Difficulty.allCases.map(\.givens)

  /// Generates `count` puzzles per target and describes the timings and givens.
  static func run(count: Int, using rng: inout some RandomNumberGenerator) -> String {
    var lines = ["givens  puzzles  avg ms  max ms  givens reached (min/avg/max)"]

    for target in targets {
      var durations: [Duration] = []
      var reached: [Int] = []

      for _ in 0..<count {
        let clock = ContinuousClock()
        var puzzle: GeneratedPuzzle?

        durations.append(clock.measure { puzzle = Generator.generate(givens: target, using: &rng) })
        reached.append(puzzle!.puzzle.filledCount)
      }

      lines.append(row(target: target, durations: durations, reached: reached))
    }

    return lines.joined(separator: "\n")
  }

  private static func row(target: Int, durations: [Duration], reached: [Int]) -> String {
    let milliseconds = durations.map {
      Double($0.components.attoseconds) / 1e15 + Double($0.components.seconds) * 1000
    }
    let average = milliseconds.reduce(0, +) / Double(milliseconds.count)
    let averageReached = Double(reached.reduce(0, +)) / Double(reached.count)

    return [
      pad(target, 6),
      pad(reached.count, 9),
      pad(average.formatted(decimals: 1), 8),
      pad(milliseconds.max()!.formatted(decimals: 1), 8),
      "  \(reached.min()!)/\(averageReached.formatted(decimals: 1))/\(reached.max()!)",
    ].joined()
  }

  private static func pad(_ value: some CustomStringConvertible, _ width: Int) -> String {
    let text = value.description

    return String(repeating: " ", count: max(0, width - text.count)) + text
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
