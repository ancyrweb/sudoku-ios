import SudokuEngine
import SwiftUI

/// Digits 1–9 and, unless told otherwise, an erase key and a notes key.
///
/// A single row under the board in portrait; a 3×3 block beside it in landscape. While
/// the notes key is on, digits go into the focused cell's notes instead.
struct NumberPad: View {
  /// How the keys are arranged.
  enum Arrangement {
    case row
    case block
  }

  let arrangement: Arrangement
  @Binding var isTakingNotes: Bool

  /// Whether the erase and notes keys are shown: a lesson only needs the digits.
  var showsEditingKeys = true

  let onDigit: (Digit) -> Void
  let onErase: () -> Void

  var body: some View {
    switch arrangement {
    case .row:
      // Keys share the width of the board.
      HStack(spacing: Theme.Space.md) {
        ForEach(Digit.all, id: \.self, content: digitKey)

        if showsEditingKeys {
          eraseKey
          notesKey
        }
      }

    case .block:
      VStack(spacing: Theme.Space.md) {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
          ForEach(0..<3) { row in
            GridRow {
              ForEach(Digit.all[(row * 3)..<(row * 3 + 3)], id: \.self, content: digitKey)
            }
          }
        }

        if showsEditingKeys {
          HStack(spacing: Theme.Space.md) {
            eraseKey
            notesKey
          }
        }
      }
      .frame(width: 240)
    }
  }

  private func digitKey(_ digit: Digit) -> some View {
    Button {
      onDigit(digit)
    } label: {
      // Smaller and lighter in notes mode, like the notes themselves.
      Text(digit.description)
        .font(isTakingNotes ? Theme.Font.keyNote : Theme.Font.key)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.keyHeight)
    }
    .buttonStyle(.bordered)
  }

  private var notesKey: some View {
    Toggle(isOn: $isTakingNotes) {
      Label("Notes", systemImage: isTakingNotes ? "pencil.circle.fill" : "pencil")
        .labelStyle(.iconOnly)
        .font(Theme.Font.keyIcon)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.keyHeight)
    }
    .toggleStyle(.button)
    .buttonStyle(.bordered)
    .accessibilityHint("Digits go into the cell's notes while this is on")
  }

  private var eraseKey: some View {
    Button(action: onErase) {
      Label("Erase", systemImage: "delete.left")
        .labelStyle(.iconOnly)
        .font(Theme.Font.keyIcon)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.keyHeight)
    }
    .buttonStyle(.bordered)
  }
}

#Preview("Row") {
  @Previewable @State var isTakingNotes = false

  NumberPad(arrangement: .row, isTakingNotes: $isTakingNotes, onDigit: { _ in }, onErase: {})
}

#Preview("Block") {
  @Previewable @State var isTakingNotes = true

  NumberPad(arrangement: .block, isTakingNotes: $isTakingNotes, onDigit: { _ in }, onErase: {})
}
