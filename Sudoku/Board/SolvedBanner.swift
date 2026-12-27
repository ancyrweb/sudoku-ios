import SwiftUI

/// Shown over the board once the puzzle is solved.
struct SolvedBanner: View {
  var body: some View {
    Label("Solved!", systemImage: "checkmark.seal.fill")
      .font(.largeTitle.bold())
      .padding(.horizontal, 32)
      .padding(.vertical, 20)
      .background(.regularMaterial, in: Capsule())
      .shadow(radius: 12)
  }
}

#Preview {
  SolvedBanner()
    .padding()
}
