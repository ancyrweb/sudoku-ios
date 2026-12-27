import SudokuGame
import SwiftUI

/// One cell of the board. Givens and the player's digits are styled differently.
struct CellView: View {
    let cell: Cell
    let side: CGFloat

    var body: some View {
        ZStack {
            Rectangle().fill(.background)
            if let digit = cell.digit {
                Text(digit.description)
                    .font(.system(size: side * 0.6, weight: cell.isGiven ? .semibold : .regular))
                    .foregroundStyle(cell.isGiven ? AnyShapeStyle(.primary) : AnyShapeStyle(.tint))
            }
        }
        .frame(width: side, height: side)
    }
}
