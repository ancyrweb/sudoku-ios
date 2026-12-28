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
    // Storage adapters for the game layer's ports (files on this device).
    .library(name: "SudokuStorage", targets: ["SudokuStorage"]),
    // Terminal front end: `swift run sudoku`. Proves the game needs no UI code.
    .executable(name: "sudoku", targets: ["SudokuCLI"]),
  ],
  targets: [
    // Optimized even in debug: grading puzzles is about 30 times slower without, which
    // makes a Hard puzzle take seconds when the app or the tests run a debug build.
    .target(name: "SudokuEngine", swiftSettings: strictSettings + [.unsafeFlags(["-O"])]),
    // Handbook.json holds the lessons, generated from Content/handbook.md (see CLAUDE.md).
    .target(
      name: "SudokuGame", dependencies: ["SudokuEngine"],
      resources: [.copy("Learning/Handbook.json")], swiftSettings: strictSettings),
    .target(
      name: "SudokuStorage", dependencies: ["SudokuGame"], swiftSettings: strictSettings),
    .executableTarget(
      name: "SudokuCLI", dependencies: ["SudokuEngine", "SudokuGame", "SudokuStorage"],
      swiftSettings: strictSettings
    ),
    .testTarget(
      name: "SudokuEngineTests", dependencies: ["SudokuEngine"], swiftSettings: strictSettings),
    .testTarget(
      name: "SudokuGameTests", dependencies: ["SudokuGame"], swiftSettings: strictSettings),
    // Plays whole games through the public API only (no @testable), like a front end.
    .testTarget(
      name: "AcceptanceTests", dependencies: ["SudokuEngine", "SudokuGame", "SudokuStorage"],
      swiftSettings: strictSettings),
    .testTarget(
      name: "SudokuStorageTests", dependencies: ["SudokuStorage"], swiftSettings: strictSettings),
    .testTarget(
      name: "SudokuCLITests", dependencies: ["SudokuCLI"], swiftSettings: strictSettings),
  ]
)
