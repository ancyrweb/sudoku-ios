import SudokuGame
import SwiftUI

/// One cell of the board.
///
/// Givens and the player's digits are styled differently. The background shows
/// whether the cell is focused, a peer of the focused cell, or neither.
struct CellView: View {
  /// How a cell relates to the focused cell.
  enum Highlight {
    case none
    case peer
    case focused
  }

  let cell: Cell
  let highlight: Highlight
  let side: CGFloat

  var body: some View {
    ZStack {
      Rectangle().fill(.background)
      Rectangle().fill(background)

      if let digit = cell.digit {
        Text(digit.description)
          .font(.system(size: side * 0.6, weight: cell.isGiven ? .semibold : .regular))
          .foregroundStyle(cell.isGiven ? AnyShapeStyle(.primary) : AnyShapeStyle(.tint))
      }
    }
    .frame(width: side, height: side)
    .contentShape(Rectangle())
  }

  private var background: AnyShapeStyle {
    switch highlight {
    case .none: AnyShapeStyle(.clear)
    case .peer: AnyShapeStyle(.tint.opacity(0.12))
    case .focused: AnyShapeStyle(.tint.opacity(0.35))
    }
  }
}
