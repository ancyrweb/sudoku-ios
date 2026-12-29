import SwiftUI

/// What the player is playing: the game's name, its version and who made it.
struct AboutView: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    NavigationStack {
      VStack(spacing: Theme.Space.xxxl) {
        VStack(spacing: Theme.Space.md) {
          Logo(side: 104)

          Text("Neuf")
            .font(Theme.Font.display)

          Text("A Sudoku with a fresh puzzle every time, solvable by logic alone.")
            .font(Theme.Font.bodySmall)
            .foregroundStyle(Theme.Palette.textMuted)
            .multilineTextAlignment(.center)
        }

        VStack(spacing: 0) {
          row("Version", AppInfo.version)
          Divider()
          row("Author", AppInfo.author)
        }
        .background(Theme.Palette.panel, in: RoundedRectangle(cornerRadius: Theme.Radius.panel))
      }
      .frame(maxWidth: Theme.Size.aboutWidth)
      .padding(Theme.Space.xxxl)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .navigationTitle("About")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { dismiss() }
        }
      }
    }
  }

  private func row(_ title: String, _ value: String) -> some View {
    HStack {
      Text(title)

      Spacer()

      Text(value)
        .foregroundStyle(Theme.Palette.textMuted)
    }
    .padding(.horizontal, Theme.Space.lg)
    .padding(.vertical, Theme.Space.md)
    .accessibilityElement(children: .combine)
  }
}

/// Facts about this build of the app.
enum AppInfo {
  /// Who made the game.
  static let author = "Anthony Cyrille"

  /// The version and build, like `0.1 (1)`, as set in the project.
  static var version: String {
    let info = Bundle.main.infoDictionary
    let version = info?["CFBundleShortVersionString"] as? String ?? "?"
    let build = info?["CFBundleVersion"] as? String ?? "?"

    return "\(version) (\(build))"
  }
}

#Preview {
  AboutView()
}
