// swift-tools-version: 6.0
import PackageDescription
import CompilerPluginSupport

let package = Package(
    name: "SwiftAST",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6), .macCatalyst(.v13)],
    products: [
        .library(
            name: "SwiftAST",
            targets: ["SwiftAST"]
        ),
        .library(
            name: "SwiftCFG",
            targets: ["SwiftCFG"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/LuizZak/MiniLexer.git", exact: "0.15.0"),
        .package(url: "https://github.com/LuizZak/MiniGraphviz.git", exact: "0.2.0"),
        .package(url: "https://github.com/LuizZak/MiniDigraph.git", exact: "0.9.1"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "604.0.0"),
    ],
    targets: [
        .macro(
            name: "SwiftASTMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "SwiftAST",
            dependencies: [
                .product(name: "MiniLexer", package: "MiniLexer"),
                "SwiftASTMacros",
            ]
        ),
        .target(
            name: "SwiftCFG",
            dependencies: [
                "SwiftAST",
                .product(name: "MiniGraphviz", package: "MiniGraphviz"),
                .product(name: "MiniDigraph", package: "MiniDigraph"),
            ]
        ),
        .testTarget(
            name: "SwiftASTTests",
            dependencies: ["SwiftAST"]
        ),
        .testTarget(
            name: "SwiftCFGTests",
            dependencies: [
                "SwiftCFG",
                .product(name: "SwiftParser", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "SwiftASTMacrosTests",
            dependencies: [
                "SwiftASTMacros",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        )
    ],
    swiftLanguageModes: [.v6]
)
