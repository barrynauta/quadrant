// swift-tools-version: 6.0
import PackageDescription

let strict: [SwiftSetting] = [.swiftLanguageMode(.v6)]

let package = Package(
    name: "Quadrant",
    platforms: [.macOS("27.0")],
    products: [
        .library(name: "QuadrantCore", targets: ["QuadrantCore"]),
        .executable(name: "focus", targets: ["focus"]),
        .executable(name: "Quadrant", targets: ["Quadrant"]),
        .executable(name: "stint-standin", targets: ["stint-standin"]),
        .executable(name: "kb-write-standin", targets: ["kb-write-standin"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.5.0"),
    ],
    targets: [
        .target(name: "QuadrantCore", swiftSettings: strict),
        .target(name: "QuadrantSystem", dependencies: ["QuadrantCore"], swiftSettings: strict),
        .target(name: "FocusCLIKit", dependencies: [
            "QuadrantCore", "QuadrantSystem",
            .product(name: "ArgumentParser", package: "swift-argument-parser"),
        ], swiftSettings: strict),
        .executableTarget(name: "focus", dependencies: ["FocusCLIKit"], swiftSettings: strict),
        .target(name: "QuadrantAppKit", dependencies: ["QuadrantCore", "QuadrantSystem"], swiftSettings: strict),
        .executableTarget(name: "Quadrant", dependencies: ["QuadrantAppKit"], swiftSettings: strict),
        .executableTarget(name: "stint-standin", dependencies: ["QuadrantCore"], swiftSettings: strict),
        .executableTarget(name: "kb-write-standin", dependencies: ["QuadrantCore", "QuadrantSystem"], swiftSettings: strict),
        .testTarget(name: "QuadrantCoreTests", dependencies: ["QuadrantCore", "QuadrantSystem", "kb-write-standin", "stint-standin"], swiftSettings: strict),
        .testTarget(name: "QuadrantAppTests", dependencies: ["QuadrantAppKit", "QuadrantCore", "QuadrantSystem", "focus", "kb-write-standin", "stint-standin"], swiftSettings: strict),
        .testTarget(name: "FocusCLITests", dependencies: ["FocusCLIKit", "QuadrantCore", "QuadrantSystem", "kb-write-standin", "stint-standin"], swiftSettings: strict),
    ]
)
