import SudokuGame
import SwiftUI

/// A page of a lesson: its paragraphs, diagrams, lists and tables, from top to bottom.
struct PageView: View {
  let page: Page

  var body: some View {
    VStack(alignment: .leading, spacing: Theme.Space.xl) {
      ForEach(Array(page.blocks.enumerated()), id: \.offset) { _, block in
        switch block {
        case .paragraph(let text):
          Text(Self.inline(text))

        case .code(let code):
          diagram(code)

        case .list(let items, let ordered):
          list(items, ordered: ordered)

        case .table(let rows):
          table(rows)
        }
      }
    }
    .font(Theme.Font.body)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// Text whose spacing matters: fixed-width, and scrolled sideways if it is too wide.
  private func diagram(_ code: String) -> some View {
    ScrollView(.horizontal) {
      Text(code)
        .font(Theme.Font.mono)
        .padding(Theme.Space.lg)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Theme.Palette.panel, in: RoundedRectangle(cornerRadius: Theme.Radius.panel))
  }

  private func list(_ items: [String], ordered: Bool) -> some View {
    VStack(alignment: .leading, spacing: Theme.Space.md) {
      ForEach(Array(items.enumerated()), id: \.offset) { index, item in
        HStack(alignment: .firstTextBaseline, spacing: Theme.Space.md) {
          Text(ordered ? "\(index + 1)." : "•")
            .monospacedDigit()
            .foregroundStyle(Theme.Palette.textMuted)

          Text(Self.inline(item))
        }
      }
    }
  }

  /// A table whose first row holds the column titles.
  private func table(_ rows: [[String]]) -> some View {
    Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 10) {
      ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
        GridRow {
          ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
            Text(Self.inline(cell))
              .fontWeight(index == 0 ? .semibold : .regular)
          }
        }

        if index == 0 { Divider() }
      }
    }
    .font(Theme.Font.bodySmall)
    .padding(Theme.Space.lg)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Theme.Palette.panel, in: RoundedRectangle(cornerRadius: Theme.Radius.panel))
  }

  /// `text` with its inline Markdown (bold, italic) applied; as written if it can't be read.
  private static func inline(_ text: String) -> AttributedString {
    let options = AttributedString.MarkdownParsingOptions(
      interpretedSyntax: .inlineOnlyPreservingWhitespace)

    return (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
  }
}

#Preview {
  PageView(
    page: Page(blocks: [
      .paragraph("**Rule:** if a cell has one remaining candidate, place it."),
      .code("Candidates before: {2,7}\nA peer becomes 2:  {7}"),
      .list(["Choose a house.", "Test combinations."], ordered: true),
      .table([["Property", "Naked subset"], ["Start with", "Cells"]]),
    ])
  )
  .padding()
}
