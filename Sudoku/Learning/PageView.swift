import SudokuGame
import SwiftUI

/// A page of a lesson: its paragraphs, diagrams, lists and tables, from top to bottom.
struct PageView: View {
  let page: Page

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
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
    .font(.title3)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// Text whose spacing matters: fixed-width, and scrolled sideways if it is too wide.
  private func diagram(_ code: String) -> some View {
    ScrollView(.horizontal) {
      Text(code)
        .font(.system(.body, design: .monospaced))
        .padding(16)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
  }

  private func list(_ items: [String], ordered: Bool) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      ForEach(Array(items.enumerated()), id: \.offset) { index, item in
        HStack(alignment: .firstTextBaseline, spacing: 10) {
          Text(ordered ? "\(index + 1)." : "•")
            .monospacedDigit()
            .foregroundStyle(.secondary)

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
    .font(.body)
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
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
