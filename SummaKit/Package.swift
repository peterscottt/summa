// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SummaKit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "SummaKit", targets: ["SummaKit"]),
    ],
    targets: [
        .target(name: "SummaKit"),
        .testTarget(name: "SummaKitTests", dependencies: ["SummaKit"]),
    ]
)
