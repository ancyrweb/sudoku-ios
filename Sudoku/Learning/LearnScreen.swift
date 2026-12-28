import SudokuGame
import SwiftUI

/// The learning page: the lessons there are, and which ones the player has learnt.
struct LearnScreen: View {
  /// What the player has learnt so far.
  let progress: LearningProgress

  /// Goes back to the home screen.
  let onHome: () -> Void

  /// Opens a lesson.
  let onLearn: (Lesson) -> Void

  var body: some View {
    VStack(spacing: 32) {
      header

      VStack(alignment: .leading, spacing: 12) {
        Text("\(progress.learntLessons.count) of \(Lesson.all.count) learnt")
          .font(.headline)
          .foregroundStyle(.secondary)

        ProgressView(
          value: Double(progress.learntLessons.count), total: Double(Lesson.all.count)
        )
        .accessibilityHidden(true)
      }

      VStack(spacing: 12) {
        ForEach(Lesson.all) { lesson in
          row(lesson)
        }
      }

      Spacer()
    }
    .frame(maxWidth: 560)
    .padding(32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var header: some View {
    HStack(spacing: 16) {
      Button(action: onHome) {
        Label("Home", systemImage: "house")
          .labelStyle(.iconOnly)
          .font(.title3)
      }

      Text("Learn")
        .font(.largeTitle.weight(.bold))

      Spacer()
    }
  }

  private func row(_ lesson: Lesson) -> some View {
    let record = progress.record(for: lesson)

    return Button {
      onLearn(lesson)
    } label: {
      HStack(spacing: 16) {
        Image(systemName: record == nil ? "graduationcap" : "checkmark.seal.fill")
          .font(.title)
          .foregroundStyle(record == nil ? Color.accentColor : Color.green)
          .frame(width: 40)

        VStack(alignment: .leading, spacing: 4) {
          Text(lesson.title)
            .font(.title3.weight(.semibold))
            .foregroundStyle(.primary)

          Text(lesson.summary)
            .font(.subheadline)
            .foregroundStyle(.secondary)

          Text(record?.summary ?? "Not learnt yet")
            .font(.footnote)
            .foregroundStyle(record == nil ? Color.secondary : Color.green)
        }
        .multilineTextAlignment(.leading)

        Spacer()

        Image(systemName: "chevron.right")
          .foregroundStyle(.tertiary)
      }
      .padding(.vertical, 8)
      .frame(maxWidth: .infinity)
    }
    .buttonStyle(.bordered)
    .buttonBorderShape(.roundedRectangle(radius: 16))
  }
}

#Preview("Nothing learnt") {
  LearnScreen(progress: LearningProgress(), onHome: {}, onLearn: { _ in })
}
