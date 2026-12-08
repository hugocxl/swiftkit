// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "swiftkit",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "SwiftKit", targets: ["SwiftKit"]),
        .executable(name: "SwiftKitGallery", targets: ["SwiftKitGallery"]),
    ],
    targets: [
        .target(name: "SwiftKit"),
        .executableTarget(name: "SwiftKitGallery", dependencies: ["SwiftKit"], path: "Examples/Gallery"),
        .testTarget(name: "SwiftKitTests", dependencies: ["SwiftKit"]),
    ]
)
