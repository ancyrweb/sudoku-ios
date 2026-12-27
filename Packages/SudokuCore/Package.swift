// swift-tools-version: 6.0
import PackageDescription

/// Applied to every target: protocol types must be written `any P`.
///
/// Warnings as errors is not set here: Xcode builds package dependencies with
/// `-suppress-warnings`, which conflicts with it. Pass `-Xswiftc -warnings-as-errors`
/// to `swift build` / `swift test` instead (see CLAUDE.md).
let strictSettings: [SwiftSetting] = [
  .enableUpcomingFeature("ExistentialAny")
]

let package = Package(
  name: "SudokuCore",
  platforms: [
    .iOS(.v18),
    .macOS(.v15),
  ],
  products: [
    // Pure domain: grid, rules, solver, generator. No UI, no I/O.
    .library(name: "SudokuEngine", targets: ["SudokuEngine"]),
    // Game session: what a player can do with a puzzle. Depends only on the engine.
    .library(name: "SudokuGame", targets: ["SudokuGame"]),
    // Terminal front end: `swift run sudoku`. Proves the game needs no UI code.
    .executable(name: "sudoku", targets: ["SudokuCLI"]),
  ],
  targets: [
    .target(name: "SudokuEngine", swiftSettings: strictSettings),
    .target(
      name: "SudokuGame", dependencies: ["SudokuEngine"], swiftSettings: strictSettings),
    .executableTarget(
      name: "SudokuCLI", dependencies: ["SudokuEngine", "SudokuGame"], swiftSettings: strictSettings
    ),
    .testTarget(
      name: "SudokuEngineTests", dependencies: ["SudokuEngine"], swiftSettings: strictSettings),
    .testTarget(
      name: "SudokuGameTests", dependencies: ["SudokuGame"], swiftSettings: strictSettings),
    // Plays whole games through the public API only (no @testable), like a front end.
    .testTarget(
      name: "AcceptanceTests", dependencies: ["SudokuEngine", "SudokuGame"],
      swiftSettings: strictSettings),
    .testTarget(
      name: "SudokuCLITests", dependencies: ["SudokuCLI"], swiftSettings: strictSettings),
  ]
)
