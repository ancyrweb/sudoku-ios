// swift-tools-version: 6.0
import PackageDescription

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
    ],
    targets: [
        .target(name: "SudokuEngine"),
        .target(name: "SudokuGame", dependencies: ["SudokuEngine"]),
        .testTarget(name: "SudokuEngineTests", dependencies: ["SudokuEngine"]),
        .testTarget(name: "SudokuGameTests", dependencies: ["SudokuGame"]),
    ]
)
