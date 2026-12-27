import Testing

@testable import SudokuEngine

struct PositionTests {
  @Test func rejectsOutOfRangeCoordinates() {
    #expect(Position(row: -1, column: 0) == nil)
    #expect(Position(row: 0, column: 9) == nil)
    #expect(Position(index: 81) == nil)
  }

  @Test func indexRoundTrips() {
    for position in Position.all {
      #expect(Position(index: position.index) == position)
    }

    #expect(Position.all.count == 81)
  }

  @Test func boxesAreNumberedLeftToRightTopToBottom() throws {
    #expect(try #require(Position(row: 0, column: 0)).box == 0)
    #expect(try #require(Position(row: 1, column: 5)).box == 1)
    #expect(try #require(Position(row: 4, column: 4)).box == 4)
    #expect(try #require(Position(row: 8, column: 8)).box == 8)
    #expect(try #require(Position(row: 6, column: 2)).box == 6)
  }

  @Test func everyCellHasTwentyDistinctPeers() {
    for position in Position.all {
      let peers = position.peers

      #expect(peers.count == 20)
      #expect(Set(peers).count == 20)
      #expect(peers.contains(position) == false)
    }
  }

  @Test func peersAreTheRowColumnAndBox() throws {
    let topLeft = try #require(Position(row: 0, column: 0))

    let peers = Set(topLeft.peers)

    #expect(peers.contains(try #require(Position(row: 0, column: 8))))  // same row
    #expect(peers.contains(try #require(Position(row: 8, column: 0))))  // same column
    #expect(peers.contains(try #require(Position(row: 2, column: 2))))  // same box
    #expect(peers.contains(try #require(Position(row: 3, column: 3))) == false)  // none of them
  }

  @Test func peerRelationIsSymmetric() {
    for position in Position.all {
      for peer in position.peers {
        #expect(peer.isPeer(of: position))
      }
    }
  }

  @Test func describesAsPlayerCoordinates() throws {
    #expect(try #require(Position(row: 2, column: 4)).description == "r3c5")
  }
}

struct DigitTests {
  @Test func acceptsOnlyOneToNine() {
    #expect(Digit(0) == nil)
    #expect(Digit(10) == nil)
    #expect(Digit.all.map(\.rawValue) == Array(1...9))
  }

  @Test func ordersByValue() {
    #expect(Digit(2)! < Digit(7)!)
    #expect((Digit(7)! < Digit(2)!) == false)
    #expect(Digit.all.shuffled().sorted() == Digit.all)
  }
}
