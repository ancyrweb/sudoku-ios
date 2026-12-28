/// Rates a puzzle by the reasoning it takes to solve it.
public enum Grader {
  /// The hardest technique needed to solve `puzzle` by logic alone, or nil if the
  /// ``Technique``s aren't enough.
  ///
  /// Solves the way a player would: always with the simplest technique that makes
  /// progress. Nil means the puzzle needs guessing (or something beyond X-Wing), or has
  /// no solution. A non-nil rating proves the solution is unique, since every step was
  /// forced. A grid with nothing left to solve rates as ``Technique/nakedSingle``.
  public static func hardestTechnique(toSolve puzzle: Grid) -> Technique? {
    guard hasConflicts(puzzle) == false else { return nil }

    var board = CandidateGrid(puzzle)
    var hardest = Technique.nakedSingle

    while board.isComplete == false {
      guard let used = Technique.allCases.first(where: { board.apply($0) }) else { return nil }

      hardest = max(hardest, used)
    }

    return hardest
  }

  /// Whether a digit repeats in a unit; like `Grid.conflicts`, but fast and allocation-free.
  private static func hasConflicts(_ grid: Grid) -> Bool {
    for unit in Position.units {
      var seen: UInt16 = 0

      for cell in unit {
        guard let digit = grid[cell] else { continue }

        let bit: UInt16 = 1 << digit.rawValue

        if seen & bit != 0 { return true }

        seen |= bit
      }
    }

    return false
  }
}

/// A grid with the candidates of every empty cell, which the techniques narrow down.
struct CandidateGrid {
  private(set) var digits: Grid

  /// Per position index; empty for filled cells.
  private(set) var candidates: [DigitSet]

  init(_ grid: Grid) {
    digits = grid
    filled = grid.filledCount
    candidates = Position.all.map { position in
      guard grid[position] == nil else { return DigitSet() }

      return DigitSet.all.subtracting(DigitSet(position.peers.compactMap { grid[$0] }))
    }
  }

  var isComplete: Bool { filled == 81 }

  /// How many cells hold a digit, kept up to date by ``place(_:at:)``.
  private var filled: Int

  /// The candidates at `position`.
  subscript(position: Position) -> DigitSet { candidates[position.index] }

  /// Replaces the candidates at `position`, as a test would set up a position.
  mutating func setCandidates(_ set: DigitSet, at position: Position) {
    candidates[position.index] = set
  }

  /// Applies `technique` once, if it finds anything; returns whether it made progress.
  mutating func apply(_ technique: Technique) -> Bool {
    switch technique {
    case .nakedSingle: nakedSingle()
    case .hiddenSingle: hiddenSingle()
    case .pointing: pointing()
    case .boxLineReduction: boxLineReduction()
    case .nakedPair: nakedSubset(size: 2)
    case .hiddenPair: hiddenSubset(size: 2)
    case .nakedTriple: nakedSubset(size: 3)
    case .hiddenTriple: hiddenSubset(size: 3)
    case .xWing: xWing()
    }
  }

  // MARK: Changes

  mutating func place(_ digit: Digit, at position: Position) {
    digits[position] = digit
    filled += 1
    candidates[position.index] = DigitSet()

    for peer in position.peers { candidates[peer.index].remove(digit) }
  }

  /// Removes `digits` from the candidates of `cells`; returns whether any was there.
  private mutating func eliminate(_ digits: DigitSet, from cells: [Position]) -> Bool {
    var changed = false

    for cell in cells where candidates[cell.index].intersection(digits).isEmpty == false {
      candidates[cell.index] = candidates[cell.index].subtracting(digits)
      changed = true
    }

    return changed
  }

  // MARK: Techniques

  private mutating func nakedSingle() -> Bool {
    guard let index = candidates.firstIndex(where: { $0.count == 1 }) else { return false }

    place(candidates[index].min()!, at: Position(index: index)!)

    return true
  }

  private mutating func hiddenSingle() -> Bool {
    // Hot: tried after every naked single runs out, so it scans bits, not arrays.
    for unit in Position.units {
      var once: UInt16 = 0
      var twice: UInt16 = 0

      for cell in unit {
        let bits = candidates[cell.index].bits
        twice |= once & bits
        once |= bits
      }

      let singles = DigitSet(bits: once & ~twice)

      guard let digit = singles.min() else { continue }

      place(digit, at: unit.first { self[$0].contains(digit) }!)

      return true
    }

    return false
  }

  private mutating func pointing() -> Bool {
    for (box, cells) in Position.boxes.enumerated() {
      for digit in Digit.all {
        var rows = 0
        var columns = 0
        var places = 0

        for cell in cells where self[cell].contains(digit) {
          rows |= 1 << cell.row
          columns |= 1 << cell.column
          places += 1
        }

        guard places > 1 else { continue }

        if rows.nonzeroBitCount == 1 {
          let line = Position.rows[rows.trailingZeroBitCount]

          if eliminate([digit], from: line.filter { $0.box != box }) { return true }
        }

        if columns.nonzeroBitCount == 1 {
          let line = Position.columns[columns.trailingZeroBitCount]

          if eliminate([digit], from: line.filter { $0.box != box }) { return true }
        }
      }
    }

    return false
  }

  private mutating func boxLineReduction() -> Bool {
    for line in Position.rows + Position.columns {
      for digit in Digit.all {
        var boxes = 0
        var places = 0

        for cell in line where self[cell].contains(digit) {
          boxes |= 1 << cell.box
          places += 1
        }

        guard places > 1, boxes.nonzeroBitCount == 1 else { continue }

        let outside = Position.boxes[boxes.trailingZeroBitCount].filter {
          line.contains($0) == false
        }

        if eliminate([digit], from: outside) { return true }
      }
    }

    return false
  }

  /// `size` cells of a unit whose candidates, together, are only `size` digits.
  private mutating func nakedSubset(size: Int) -> Bool {
    for unit in Position.units {
      // Bit i stands for unit[i]: the cells with 2…size candidates.
      var open = 0

      for (i, cell) in unit.enumerated() where (2...size).contains(self[cell].count) {
        open |= 1 << i
      }

      for chosen in Self.subsets(of: open, size: size) {
        var union: UInt16 = 0

        for i in Self.members(of: chosen) { union |= self[unit[i]].bits }

        guard union.nonzeroBitCount == size else { continue }

        let others = Self.members(of: 0x1FF & ~chosen).map { unit[$0] }

        if eliminate(DigitSet(bits: union), from: others) { return true }
      }
    }

    return false
  }

  /// `size` digits that, together, have only `size` places in a unit.
  private mutating func hiddenSubset(size: Int) -> Bool {
    for unit in Position.units {
      // places[d]: bit i set when digit d can go in unit[i]. `open`: bit d set for
      // digits with 2…size places.
      var places = [Int](repeating: 0, count: 10)
      var open = 0

      for digit in Digit.all {
        for (i, cell) in unit.enumerated() where self[cell].contains(digit) {
          places[digit.rawValue] |= 1 << i
        }

        if (2...size).contains(places[digit.rawValue].nonzeroBitCount) {
          open |= 1 << digit.rawValue
        }
      }

      for chosen in Self.subsets(of: open, size: size) {
        let cells = Self.members(of: chosen).reduce(0) { $0 | places[$1] }

        guard cells.nonzeroBitCount == size else { continue }

        let others = DigitSet.all.subtracting(DigitSet(bits: UInt16(chosen)))

        if eliminate(others, from: Self.members(of: cells).map { unit[$0] }) { return true }
      }
    }

    return false
  }

  private mutating func xWing() -> Bool {
    for digit in Digit.all {
      if xWing(digit, lines: Position.rows, crossLines: Position.columns, across: \.column) {
        return true
      }
      if xWing(digit, lines: Position.columns, crossLines: Position.rows, across: \.row) {
        return true
      }
    }

    return false
  }

  /// An X-Wing on two of `lines`, clearing `digit` from the rest of two `crossLines`.
  ///
  /// `across` gives the index of a cell's cross line (its column, when lines are rows).
  private mutating func xWing(
    _ digit: Digit, lines: [[Position]], crossLines: [[Position]],
    across: KeyPath<Position, Int>
  ) -> Bool {
    // For each line, the cross lines where `digit` can go, as bits.
    let crosses = lines.map { line in
      line.reduce(0) { self[$1].contains(digit) ? $0 | 1 << $1[keyPath: across] : $0 }
    }

    for first in 0..<9 where crosses[first].nonzeroBitCount == 2 {
      for second in (first + 1)..<9 where crosses[second] == crosses[first] {
        let rest = Self.members(of: crosses[first]).flatMap { crossLines[$0] }.filter {
          lines[first].contains($0) == false && lines[second].contains($0) == false
        }

        if eliminate([digit], from: rest) { return true }
      }
    }

    return false
  }

  // MARK: Bits

  /// The indices of the bits set in `mask`, lowest first.
  private static func members(of mask: Int) -> [Int] {
    (0..<16).filter { mask & 1 << $0 != 0 }
  }

  /// Every submask of `mask` with exactly `size` bits set.
  private static func subsets(of mask: Int, size: Int) -> [Int] {
    guard mask.nonzeroBitCount >= size else { return [] }

    var subsets: [Int] = []
    var sub = mask

    while sub > 0 {
      if sub.nonzeroBitCount == size { subsets.append(sub) }
      sub = (sub - 1) & mask
    }

    return subsets
  }
}
