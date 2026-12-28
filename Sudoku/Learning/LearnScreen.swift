import SudokuGame
import SwiftUI

/// The learning page: the handbook's lessons, chapter by chapter, and which ones the
/// player has learnt.
struct LearnScreen: View {
  /// What the player has learnt so far.
  let progress: LearningProgress

  /// Goes back to the home screen.
  let onHome: () -> Void

  /// Opens a lesson.
  let onLearn: (Lesson) -> Void

  var body: some View {
    VStack(spacing: 24) {
      header

      ScrollView {
        LazyVStack(alignment: .leading, spacing: 32) {
          ForEach(Handbook.shared.chapters) { chapter in
            section(chapter)
          }
        }
        .padding(.bottom, 32)
      }
      .scrollIndicators(.hidden)
    }
    .frame(maxWidth: 640)
    .padding([.horizontal, .top], 32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(spacing: 16) {
        Button(action: onHome) {
          Label("Home", systemImage: "house")
            .labelStyle(.iconOnly)
            .font(.title3)
        }

        Text("Learn")
          .font(.largeTitle.weight(.bold))

        Spacer()

        Text("\(progress.learntLessons.count) of \(Lesson.all.count) learnt")
          .font(.headline)
          .monospacedDigit()
          .foregroundStyle(.secondary)
      }

      ProgressView(value: Double(progress.learntLessons.count), total: Double(Lesson.all.count))
        .accessibilityHidden(true)
    }
  }

  private func section(_ chapter: Chapter) -> some View {
    let learnt = chapter.lessons.filter(progress.hasLearnt).count

    return VStack(alignment: .leading, spacing: 10) {
      HStack(alignment: .firstTextBaseline) {
        Text(chapter.title)
          .font(.title2.weight(.semibold))

        Spacer()

        Text("\(learnt) of \(chapter.lessons.count)")
          .font(.subheadline)
          .monospacedDigit()
          .foregroundStyle(learnt == chapter.lessons.count ? Color.green : Color.secondary)
      }

      ForEach(chapter.lessons) { lesson in
        row(lesson)
      }
    }
  }

  private func row(_ lesson: Lesson) -> some View {
    let isLearnt = progress.hasLearnt(lesson)

    return Button {
      onLearn(lesson)
    } label: {
      HStack(spacing: 16) {
        Image(systemName: isLearnt ? "checkmark.seal.fill" : icon(for: lesson))
          .font(.title2)
          .foregroundStyle(isLearnt ? Color.green : Color.accentColor)
          .frame(width: 36)

        VStack(alignment: .leading, spacing: 3) {
          Text(lesson.title)
            .font(.title3.weight(.medium))
            .foregroundStyle(.primary)

          if lesson.summary.isEmpty == false {
            Text(lesson.summary)
              .font(.subheadline)
              .foregroundStyle(.secondary)
              .lineLimit(2)
          }

          Text(progress.status(of: lesson))
            .font(.footnote)
            .foregroundStyle(isLearnt ? Color.green : Color.secondary)
        }
        .multilineTextAlignment(.leading)

        Spacer()

        Image(systemName: "chevron.right")
          .foregroundStyle(.tertiary)
      }
      .padding(.vertical, 6)
      .frame(maxWidth: .infinity)
    }
    .buttonStyle(.bordered)
    .buttonBorderShape(.roundedRectangle(radius: 16))
  }

  /// A pencil for lessons with practice on a board, a book for those that are read.
  private func icon(for lesson: Lesson) -> String {
    lesson.practice == nil ? "book" : "square.and.pencil"
  }
}

#Preview("Nothing learnt") {
  LearnScreen(progress: LearningProgress(), onHome: {}, onLearn: { _ in })
}
