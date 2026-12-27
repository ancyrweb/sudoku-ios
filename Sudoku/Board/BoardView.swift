import SudokuEngine
import SudokuGame
import SwiftUI

/// The 9×9 board: cells plus grid lines, always square.
struct BoardView: View {
    let game: Game

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let cellSide = side / 9

            ZStack(alignment: .topLeading) {
                ForEach(Position.all, id: \.self) { position in
                    CellView(cell: game.cell(at: position), side: cellSide)
                        .offset(x: CGFloat(position.column) * cellSide,
                                y: CGFloat(position.row) * cellSide)
                }
                GridLines(cellSide: cellSide)
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

/// Thin lines between cells, thick lines between boxes and around the board.
private struct GridLines: View {
    let cellSide: CGFloat

    var body: some View {
        Canvas { context, size in
            for index in 1...8 {
                let offset = CGFloat(index) * cellSide
                var path = Path()
                path.move(to: CGPoint(x: offset, y: 0))
                path.addLine(to: CGPoint(x: offset, y: size.height))
                path.move(to: CGPoint(x: 0, y: offset))
                path.addLine(to: CGPoint(x: size.width, y: offset))

                let isBoxEdge = index % 3 == 0
                context.stroke(
                    path,
                    with: .color(isBoxEdge ? .primary : .secondary.opacity(0.5)),
                    lineWidth: isBoxEdge ? 3 : 1
                )
            }
        }
        // Drawn inside the edge so it isn't clipped to half its width.
        .overlay(Rectangle().strokeBorder(.primary, lineWidth: 3))
        .allowsHitTesting(false)
    }
}

#Preview {
    BoardView(game: .sample)
        .padding()
}
