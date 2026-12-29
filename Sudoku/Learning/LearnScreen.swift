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
    VStack(spacing: Theme.Space.xxl) {
      header

      ScrollView {
        LazyVStack(alignment: .leading, spacing: Theme.Space.xxxl) {
          ForEach(Handbook.shared.chapters) { chapter in
            section(chapter)
          }
        }
        .padding(.bottom, Theme.Space.xxxl)
      }
      .scrollIndicators(.hidden)
    }
    .frame(maxWidth: Theme.Size.readingWidth)
    .padding([.horizontal, .top], Theme.Space.xxxl)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: Theme.Space.md) {
      HStack(spacing: Theme.Space.lg) {
        Button(action: onHome) {
          Label("Home", systemImage: "house")
            .labelStyle(.iconOnly)
            .font(Theme.Font.body)
        }

        Text("Learn")
          .font(Theme.Font.display)

        Spacer()

        Text("\(progress.learntLessons.count) of \(Lesson.all.count) learnt")
          .font(Theme.Font.label)
          .monospacedDigit()
          .foregroundStyle(Theme.Palette.textMuted)
      }

      ProgressView(value: Double(progress.learntLessons.count), total: Double(Lesson.all.count))
        .accessibilityHidden(true)
    }
  }

  private func section(_ chapter: Chapter) -> some View {
    let learnt = chapter.lessons.filter(progress.hasLearnt).count

    return VStack(alignment: .leading, spacing: Theme.Space.md) {
      HStack(alignment: .firstTextBaseline) {
        Text(chapter.title)
          .font(Theme.Font.sectionTitle)

        Spacer()

        Text("\(learnt) of \(chapter.lessons.count)")
          .font(Theme.Font.detail)
          .monospacedDigit()
          .foregroundStyle(
            learnt == chapter.lessons.count ? Theme.Palette.success : Theme.Palette.neutral)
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
      HStack(spacing: Theme.Space.lg) {
        Image(systemName: isLearnt ? "checkmark.seal.fill" : icon(for: lesson))
          .font(Theme.Font.rowIcon)
          .foregroundStyle(isLearnt ? Theme.Palette.success : Theme.Palette.accent)
          .frame(width: Theme.Size.rowIconWidth)

        VStack(alignment: .leading, spacing: Theme.Space.xs) {
          Text(lesson.title)
            .font(Theme.Font.rowTitle)
            .foregroundStyle(Theme.Palette.text)

          if lesson.summary.isEmpty == false {
            Text(lesson.summary)
              .font(Theme.Font.detail)
              .foregroundStyle(Theme.Palette.textMuted)
              .lineLimit(2)
          }

          Text(progress.status(of: lesson))
            .font(Theme.Font.caption)
            .foregroundStyle(isLearnt ? Theme.Palette.success : Theme.Palette.neutral)
        }
        .multilineTextAlignment(.leading)

        Spacer()

        Image(systemName: "chevron.right")
          .foregroundStyle(Theme.Palette.textFaint)
      }
      .padding(.vertical, Theme.Space.sm)
      .frame(maxWidth: .infinity)
    }
    .buttonStyle(.bordered)
    .buttonBorderShape(.roundedRectangle(radius: Theme.Radius.card))
  }

  /// A pencil for lessons with practice on a board, a book for those that are read.
  private func icon(for lesson: Lesson) -> String {
    lesson.practice == nil ? "book" : "square.and.pencil"
  }
}

#Preview("Nothing learnt") {
  LearnScreen(progress: LearningProgress(), onHome: {}, onLearn: { _ in })
}
