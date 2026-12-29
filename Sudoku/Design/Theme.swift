import SwiftUI

/// The app's design system: every colour, font, size and timing the views use.
///
/// Views never write a literal colour, font or spacing: they name a token from here, so
/// the look of the whole app changes in one place. Tokens are named after what they are
/// for (`danger`, `rowTitle`), not after what they look like (`red`, `title3`).
///
/// What scales with the size of a cell (the board's digits, the logo) is kept as a
/// proportion, in ``Theme/Board`` and in `Logo`.
enum Theme {
  /// Colours and fills.
  enum Palette {
    // Brand

    /// The colour of what can be tapped, and of the player's own digits.
    static let accent = Color.accentColor
    /// The logo's background at its top.
    static let brandDusk = Color(red: 0.204, green: 0.227, blue: 0.478)
    /// The logo's background at its bottom, and the colour of its digit.
    static let brandNight = Color(red: 0.090, green: 0.102, blue: 0.227)
    /// The logo's lit cell.
    static let brandAmber = Color(red: 1, green: 0.714, blue: 0.153)
    /// The logo's unlit cells.
    static let brandCell = Color.white.opacity(0.14)

    // Meaning

    /// Something is right, or done: a correct answer, a lesson learnt.
    static let success = Color.green
    /// Something is wrong: a conflict, a refused move, a wrong answer.
    static let danger = Color.red
    /// The digit the player is looking at, wherever else it stands.
    static let highlight = Color.orange

    // Text

    // These three are levels of the surrounding colour, not fixed colours: inside a
    // button they follow its tint.

    /// Main text, and the digits that are part of the puzzle.
    static let text = HierarchicalShapeStyle.primary
    /// Text that supports the main text.
    static let textMuted = HierarchicalShapeStyle.secondary
    /// A grey for a status that stays grey wherever it stands, even inside a button.
    static let neutral = Color.secondary
    /// Decorations that should barely show, like a row's chevron.
    static let textFaint = HierarchicalShapeStyle.tertiary

    /// How much of a detail shows on the accent colour, under a button's label.
    static let detailOnAccent: Double = 0.85

    // Surfaces

    /// The background of a cell, under any highlight.
    static let surface = BackgroundStyle.background
    /// A card that floats over the screen.
    static let card = Material.regularMaterial
    /// A panel set in the page: a diagram, a table, a list of facts.
    static var panel: some ShapeStyle { HierarchicalShapeStyle.quaternary.opacity(0.5) }
    /// The tint behind a message that says `tone` (``success`` or ``danger``).
    static func wash(_ tone: Color) -> Color { tone.opacity(0.12) }

    // Board

    /// A cell in the row, column or box of the focused cell.
    static var cellPeer: some ShapeStyle { TintShapeStyle.tint.opacity(0.12) }
    /// The focused cell.
    static var cellFocused: some ShapeStyle { TintShapeStyle.tint.opacity(0.35) }
    /// A cell holding the focused cell's digit: another hue, to stand out from the peers.
    static let cellSameDigit = highlight.opacity(0.3)
    /// A cell whose digit is repeated in its row, column or box.
    static let cellConflict = danger.opacity(0.15)
    /// A cell pointed out for having made the game refuse a move.
    static let cellPointedOut = danger.opacity(0.3)
    /// Behind a note that shows the focused cell's digit.
    static let noteEmphasis = highlight.opacity(0.2)
    /// The lines between boxes and around the board.
    static let gridLine = Color.primary
    /// The lines between the cells of a box.
    static let gridLineThin = Color.secondary.opacity(0.5)
  }

  /// Fonts, which all follow the player's text size setting.
  enum Font {
    /// The name of the game and of a page: the biggest text on screen.
    static let display = SwiftUI.Font.largeTitle.weight(.bold)
    /// The title of a screen the player works in: the level, the lesson.
    static let screenTitle = SwiftUI.Font.title.weight(.semibold)
    /// The title of a section, and the label of the main button.
    static let sectionTitle = SwiftUI.Font.title2.weight(.semibold)
    /// The title of a row in a list.
    static let rowTitle = SwiftUI.Font.title3.weight(.medium)
    /// The label of a button that moves on.
    static let action = SwiftUI.Font.title3.weight(.semibold)
    /// Text to read on a page, and the tools of a screen.
    static let body = SwiftUI.Font.title3
    /// Denser text: tables and facts.
    static let bodySmall = SwiftUI.Font.body
    /// Text whose spacing matters, like a diagram.
    static let mono = SwiftUI.Font.system(.body, design: .monospaced)
    /// A short label above a group.
    static let label = SwiftUI.Font.headline
    /// A line of detail under a title.
    static let detail = SwiftUI.Font.subheadline
    /// The smallest text: a status.
    static let caption = SwiftUI.Font.footnote
    /// The icon of a row.
    static let rowIcon = SwiftUI.Font.title2
    /// A digit key of the pad when it places digits.
    static let key = SwiftUI.Font.title.weight(.medium)
    /// A digit key of the pad when it takes notes: smaller, like the notes themselves.
    static let keyNote = SwiftUI.Font.title3
    /// The icon of a key of the pad.
    static let keyIcon = SwiftUI.Font.title
    /// The picture that celebrates the end of a lesson.
    static let hero = SwiftUI.Font.system(size: 72)
  }

  /// Distances between and around things, in points.
  enum Space {
    /// Between two lines that read as one.
    static let xxs: CGFloat = 2
    /// Between a title and its detail.
    static let xs: CGFloat = 4
    /// Inside a compact control.
    static let sm: CGFloat = 8
    /// Between items of a group.
    static let md: CGFloat = 12
    /// Inside a panel, and between a control and its neighbour.
    static let lg: CGFloat = 16
    /// Between the blocks of a page.
    static let xl: CGFloat = 20
    /// Between the parts of a screen, and inside a card.
    static let xxl: CGFloat = 24
    /// Around a screen, and between its sections.
    static let xxxl: CGFloat = 32
    /// Between the two halves of a screen, like the board and the pad.
    static let huge: CGFloat = 40
  }

  /// Corner radii, in points.
  enum Radius {
    /// A panel set in the page.
    static let panel: CGFloat = 12
    /// A card, or a row that can be tapped.
    static let card: CGFloat = 16
  }

  /// Sizes that aren't distances, in points.
  enum Size {
    /// The widest a column of text to read gets.
    static let readingWidth: CGFloat = 640
    /// The widest the home screen's column gets.
    static let homeWidth: CGFloat = 440
    /// The widest the about page gets.
    static let aboutWidth: CGFloat = 360
    /// The widest a lone button gets.
    static let buttonWidth: CGFloat = 240
    /// The least height of a button that moves on.
    static let buttonHeight: CGFloat = 48
    /// The least height of the main button of a screen.
    static let mainButtonHeight: CGFloat = 64
    /// The least height of a key of the pad.
    static let keyHeight: CGFloat = 56
    /// The width kept for the icon of a row, so titles line up.
    static let rowIconWidth: CGFloat = 36
    /// The blur of the shadow under what floats over the board.
    static let shadow: CGFloat = 12
  }

  /// The board, whose content scales with the side of a cell.
  enum Board {
    /// The width of the lines between boxes and around the board, in points.
    static let boxLine: CGFloat = 3
    /// The width of the lines between cells, in points.
    static let cellLine: CGFloat = 1
    /// The size of a digit, as a share of the cell's side.
    static let digitScale: CGFloat = 0.6
    /// The size of a note, as a share of the cell's side.
    static let noteScale: CGFloat = 0.24
    /// How many notes' spots fit in the cell's side (a bit more than 3, to leave a margin).
    static let noteSpots: CGFloat = 3.4
    /// The frame around a pointed-out cell, as a share of its side.
    static let pointerScale: CGFloat = 0.05
    /// The thinnest that frame gets, in points.
    static let pointerLine: CGFloat = 2
    /// The weight of a digit that is part of the puzzle.
    static let givenWeight = SwiftUI.Font.Weight.semibold
    /// The weight of a digit the player placed.
    static let entryWeight = SwiftUI.Font.Weight.regular
    /// The weight of a note.
    static let noteWeight = SwiftUI.Font.Weight.medium
    /// The weight of a note that shows the focused cell's digit.
    static let noteEmphasisWeight = SwiftUI.Font.Weight.heavy
  }

  /// Animations and timings.
  enum Motion {
    /// Going from one screen to another.
    static let screen = Animation.easeInOut(duration: 0.25)
    /// Pointing cells out, and letting go of them.
    static let pointOut = Animation.easeOut(duration: 0.2)
    /// The banner that celebrates a solved puzzle.
    static let celebrate = Animation.spring(duration: 0.5, bounce: 0.4)
    /// How long cells stay pointed out after a refused move.
    static let pointOutDuration = Duration.seconds(1.5)
    /// The pause between two digits when the game fills in the solution.
    static let solveStep = Duration.milliseconds(70)
  }
}
