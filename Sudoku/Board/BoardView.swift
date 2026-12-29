import SudokuEngine
import SudokuGame
import SwiftUI

/// The 9×9 board: cells plus grid lines, always square.
///
/// Tapping a cell asks to focus it. The focused cell and its peers are highlighted, and so
/// are the other cells and notes holding the focused cell's digit. Cells can also be
/// pointed out for a moment, to show why a move was refused.
struct BoardView: View {
  let game: Game
  let focus: Position?

  /// The cells to point out: those that made the game refuse the player's last move.
  var pointedOut: Set<Position> = []

  /// Called with the cell the player tapped.
  let onSelect: (Position) -> Void

  var body: some View {
    GeometryReader { proxy in
      let side = min(proxy.size.width, proxy.size.height)
      let cellSide = side / 9
      let highlights = game.highlights(focus: focus)
      let conflicts = game.conflicts

      ZStack(alignment: .topLeading) {
        ForEach(Position.all, id: \.self) { position in
          CellView(
            cell: game.cell(at: position),
            notes: game.notes(at: position),
            highlight: highlight(for: position, in: highlights),
            emphasizedNote: highlights.digit,
            isInConflict: conflicts.contains(position),
            isPointedOut: pointedOut.contains(position),
            side: cellSide
          )
          .onTapGesture { onSelect(position) }
          .offset(
            x: CGFloat(position.column) * cellSide,
            y: CGFloat(position.row) * cellSide)
        }

        GridLines(cellSide: cellSide)
      }
      .frame(width: side, height: side)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .aspectRatio(1, contentMode: .fit)
  }

  private func highlight(for position: Position, in highlights: Highlights) -> CellView.Highlight {
    if position == highlights.focus { return .focused }
    if highlights.holdsDigit(position) { return .sameDigit }
    if highlights.isPeer(position) { return .peer }

    return .none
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
          with: .color(isBoxEdge ? Theme.Palette.gridLine : Theme.Palette.gridLineThin),
          lineWidth: isBoxEdge ? Theme.Board.boxLine : Theme.Board.cellLine
        )
      }
    }
    // Drawn inside the edge so it isn't clipped to half its width.
    .overlay(Rectangle().strokeBorder(Theme.Palette.gridLine, lineWidth: Theme.Board.boxLine))
    .allowsHitTesting(false)
  }
}

#Preview {
  @Previewable @State var focus = Position(row: 4, column: 4)

  BoardView(game: .sample, focus: focus, onSelect: { focus = $0 })
    .padding()
}
