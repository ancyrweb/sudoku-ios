import SudokuEngine
import SudokuGame
import SwiftUI

/// One cell of the board.
///
/// Givens and the player's digits are styled differently, and an empty cell shows its
/// notes in a 3×3 layout. The background shows whether the cell is focused, holds the
/// focused cell's digit, is a peer of the focused cell, or none of these. A digit in
/// conflict is drawn in red on a red tint, whatever the highlight, and so is a cell
/// pointed out for having made the game refuse a move.
struct CellView: View {
  /// How a cell relates to the focused cell.
  enum Highlight {
    case none
    case peer
    case sameDigit
    case focused
  }

  let cell: Cell
  let notes: DigitSet
  let highlight: Highlight

  /// The note digit to make stand out, if any: the focused cell's digit.
  let emphasizedNote: Digit?

  /// Whether the cell's digit is repeated in its row, column or box.
  let isInConflict: Bool

  /// Whether the cell is being pointed out: its digit made the game refuse a move.
  var isPointedOut = false
  let side: CGFloat

  var body: some View {
    ZStack {
      Rectangle().fill(Theme.Palette.surface)
      Rectangle().fill(background)

      if isInConflict {
        Rectangle().fill(Theme.Palette.cellConflict)
      }

      if isPointedOut {
        Rectangle().fill(Theme.Palette.cellPointedOut)
        Rectangle().strokeBorder(
          Theme.Palette.danger,
          lineWidth: max(Theme.Board.pointerLine, side * Theme.Board.pointerScale))
      }

      if let digit = cell.digit {
        Text(digit.description)
          .font(
            .system(
              size: side * Theme.Board.digitScale,
              weight: cell.isGiven ? Theme.Board.givenWeight : Theme.Board.entryWeight)
          )
          .foregroundStyle(digitStyle)
      } else if notes.isEmpty == false {
        NotesGrid(notes: notes, emphasized: emphasizedNote, side: side)
      }
    }
    .frame(width: side, height: side)
    .contentShape(Rectangle())
  }

  private var digitStyle: AnyShapeStyle {
    if isInConflict || isPointedOut { return AnyShapeStyle(Theme.Palette.danger) }

    return cell.isGiven ? AnyShapeStyle(Theme.Palette.text) : AnyShapeStyle(Theme.Palette.accent)
  }

  private var background: AnyShapeStyle {
    switch highlight {
    case .none: AnyShapeStyle(.clear)
    case .peer: AnyShapeStyle(Theme.Palette.cellPeer)
    // Another hue, so the same digit stands out from the peers it often sits among.
    case .sameDigit: AnyShapeStyle(Theme.Palette.cellSameDigit)
    case .focused: AnyShapeStyle(Theme.Palette.cellFocused)
    }
  }
}

/// A cell's notes, each digit in its own spot: 1 top-left to 9 bottom-right.
private struct NotesGrid: View {
  let notes: DigitSet
  let emphasized: Digit?
  let side: CGFloat

  var body: some View {
    Grid(horizontalSpacing: 0, verticalSpacing: 0) {
      ForEach(0..<3) { row in
        GridRow {
          ForEach(1...3, id: \.self) { offset in
            let digit = Digit(row * 3 + offset)!

            let isEmphasized = digit == emphasized

            Text(notes.contains(digit) ? digit.description : " ")
              .font(
                .system(
                  size: side * Theme.Board.noteScale,
                  weight: isEmphasized ? Theme.Board.noteEmphasisWeight : Theme.Board.noteWeight)
              )
              .foregroundStyle(
                isEmphasized
                  ? AnyShapeStyle(Theme.Palette.highlight) : AnyShapeStyle(Theme.Palette.textMuted)
              )
              .frame(width: side / Theme.Board.noteSpots, height: side / Theme.Board.noteSpots)
              .background(
                isEmphasized && notes.contains(digit) ? Theme.Palette.noteEmphasis : .clear,
                in: Circle())
          }
        }
      }
    }
  }
}
