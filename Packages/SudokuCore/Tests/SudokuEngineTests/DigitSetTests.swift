import Foundation
import Testing

@testable import SudokuEngine

struct DigitSetTests {
  let one = Digit(1)!
  let two = Digit(2)!
  let five = Digit(5)!

  @Test func startsEmptyAndCounts() {
    var set = DigitSet()
    #expect(set.isEmpty)

    set.insert(five)
    set.insert(one)
    set.insert(five)

    #expect(set.count == 2)
    #expect(set.contains(one))
    #expect(set.contains(two) == false)
  }

  @Test func togglesAndRemoves() {
    var set: DigitSet = [one, two]

    set.toggle(two)
    set.toggle(five)
    set.remove(one)

    #expect(Array(set) == [five])
  }

  @Test func iteratesInOrder() {
    let set: DigitSet = [five, one, two]

    #expect(Array(set) == [one, two, five])
    #expect(Array(DigitSet.all) == Digit.all)
  }

  @Test func combines() {
    let a: DigitSet = [one, two]
    let b: DigitSet = [two, five]

    #expect(a.union(b) == [one, two, five])
    #expect(a.intersection(b) == [two])
    #expect(a.subtracting(b) == [one])
  }

  @Test func codesAsAString() throws {
    let set: DigitSet = [five, one, two]

    let data = try JSONEncoder().encode(set)

    #expect(String(decoding: data, as: UTF8.self) == "\"125\"")
    #expect(try JSONDecoder().decode(DigitSet.self, from: data) == set)
    #expect(try JSONDecoder().decode(DigitSet.self, from: Data("\"\"".utf8)).isEmpty)
  }

  @Test func rejectsAnythingButDigits() {
    for text in ["\"1a\"", "\"0\""] {
      #expect(throws: DecodingError.self) {
        try JSONDecoder().decode(DigitSet.self, from: Data(text.utf8))
      }
    }
  }
}
