import SwiftUI

/// The game's mark, as on the app icon: a 3×3 board whose ninth cell is lit and holds a 9.
struct Logo: View {
  /// The length of the mark's side.
  var side: CGFloat = 132

  var body: some View {
    let spacing = side * 0.034

    Grid(horizontalSpacing: spacing, verticalSpacing: spacing) {
      ForEach(0..<3) { row in
        GridRow {
          ForEach(0..<3) { column in
            tile(isNinth: row == 2 && column == 2)
          }
        }
      }
    }
    .padding(side * 0.145)
    .frame(width: side, height: side)
    .background(
      LinearGradient(colors: [.logoDusk, .logoNight], startPoint: .top, endPoint: .bottom)
    )
    .clipShape(RoundedRectangle(cornerRadius: side * 0.225, style: .continuous))
    .accessibilityHidden(true)
  }

  private func tile(isNinth: Bool) -> some View {
    RoundedRectangle(cornerRadius: side * 0.045, style: .continuous)
      .fill(isNinth ? Color.logoAmber : Color.white.opacity(0.14))
      .overlay {
        if isNinth {
          Text("9")
            .font(.system(size: side * 0.18, weight: .heavy, design: .rounded))
            .foregroundStyle(Color.logoNight)
        }
      }
  }
}

extension Color {
  /// The icon's background at its top.
  fileprivate static let logoDusk = Color(red: 0.204, green: 0.227, blue: 0.478)
  /// The icon's background at its bottom, and the colour of its digit.
  fileprivate static let logoNight = Color(red: 0.090, green: 0.102, blue: 0.227)
  /// The lit cell.
  fileprivate static let logoAmber = Color(red: 1, green: 0.714, blue: 0.153)
}

#Preview {
  Logo()
}
