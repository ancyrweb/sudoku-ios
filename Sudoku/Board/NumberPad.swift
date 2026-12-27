import SudokuEngine
import SwiftUI

/// Digits 1–9 and an erase key.
///
/// A single row under the board in portrait; a 3×3 block beside it in landscape.
struct NumberPad: View {
  /// How the keys are arranged.
  enum Arrangement {
    case row
    case block
  }

  let arrangement: Arrangement
  let onDigit: (Digit) -> Void
  let onErase: () -> Void

  var body: some View {
    switch arrangement {
    case .row:
      // Keys share the width of the board.
      HStack(spacing: 12) {
        ForEach(Digit.all, id: \.self, content: digitKey)
        eraseKey
      }

    case .block:
      VStack(spacing: 12) {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
          ForEach(0..<3) { row in
            GridRow {
              ForEach(Digit.all[(row * 3)..<(row * 3 + 3)], id: \.self, content: digitKey)
            }
          }
        }

        eraseKey
      }
      .frame(width: 240)
    }
  }

  private func digitKey(_ digit: Digit) -> some View {
    Button {
      onDigit(digit)
    } label: {
      Text(digit.description)
        .font(.title.weight(.medium))
        .frame(maxWidth: .infinity, minHeight: 56)
    }
    .buttonStyle(.bordered)
  }

  private var eraseKey: some View {
    Button(action: onErase) {
      Label("Erase", systemImage: "delete.left")
        .labelStyle(.iconOnly)
        .font(.title)
        .frame(maxWidth: .infinity, minHeight: 56)
    }
    .buttonStyle(.bordered)
  }
}

#Preview("Row") {
  NumberPad(arrangement: .row, onDigit: { _ in }, onErase: {})
}

#Preview("Block") {
  NumberPad(arrangement: .block, onDigit: { _ in }, onErase: {})
}
