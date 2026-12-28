// Draws the app icon: a 3×3 board whose ninth cell is lit and holds a 9 ("neuf").
//
// Run from the repo root:
//   swift Tools/AppIcon.swift Sudoku/Assets.xcassets/AppIcon.appiconset/AppIcon.png

import AppKit

let side = 1024
let margin: CGFloat = 148
let gap: CGFloat = 34
let tile = (CGFloat(side) - 2 * margin - 2 * gap) / 3

func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
  CGColor(
    red: CGFloat((hex >> 16) & 0xFF) / 255,
    green: CGFloat((hex >> 8) & 0xFF) / 255,
    blue: CGFloat(hex & 0xFF) / 255,
    alpha: alpha)
}

guard CommandLine.arguments.count == 2 else {
  print("Usage: swift Tools/AppIcon.swift <output.png>")
  exit(1)
}

// Opaque: iOS refuses icons with an alpha channel, and rounds the corners itself.
let context = CGContext(
  data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
  space: CGColorSpace(name: CGColorSpace.sRGB)!,
  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

// Background: night blue, a little lighter at the top.
let background = CGGradient(
  colorsSpace: nil, colors: [color(0x343A7A), color(0x171A3A)] as CFArray, locations: [0, 1])!
context.drawLinearGradient(
  background, start: CGPoint(x: 0, y: side), end: CGPoint(x: 0, y: 0), options: [])

// The board. Core Graphics counts rows from the bottom, so row 0 is the last one.
for row in 0..<3 {
  for column in 0..<3 {
    let rect = CGRect(
      x: margin + CGFloat(column) * (tile + gap),
      y: margin + CGFloat(row) * (tile + gap),
      width: tile, height: tile)
    let isNinth = row == 0 && column == 2

    context.addPath(CGPath(roundedRect: rect, cornerWidth: 46, cornerHeight: 46, transform: nil))
    context.setFillColor(isNinth ? color(0xFFB627) : color(0xFFFFFF, alpha: 0.14))
    context.fillPath()

    guard isNinth else { continue }

    let font = NSFont.systemFont(ofSize: 190, weight: .heavy)
    let rounded = font.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor: $0, size: 190) }
    let nine = NSAttributedString(
      string: "9",
      attributes: [
        .font: rounded ?? font,
        .foregroundColor: NSColor(cgColor: color(0x171A3A))!,
      ])
    let size = nine.size()

    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    nine.draw(at: CGPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2))
    NSGraphicsContext.current = nil
  }
}

let image = NSBitmapImageRep(cgImage: context.makeImage()!)
let png = image.representation(using: .png, properties: [:])!
try png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
