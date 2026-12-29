import SwiftUI

/// Shown over the board once the puzzle is solved.
struct SolvedBanner: View {
  var body: some View {
    Label("Solved!", systemImage: "checkmark.seal.fill")
      .font(Theme.Font.display)
      .padding(.horizontal, Theme.Space.xxxl)
      .padding(.vertical, Theme.Space.xl)
      .background(Theme.Palette.card, in: Capsule())
      .shadow(radius: Theme.Size.shadow)
  }
}

#Preview {
  SolvedBanner()
    .padding()
}
