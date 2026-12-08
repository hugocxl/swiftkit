// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "swiftui-kit",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "SwiftUIKit", targets: ["SwiftUIKit"]),
        .executable(name: "SwiftUIKitGallery", targets: ["SwiftUIKitGallery"]),
    ],
    targets: [
        .target(name: "SwiftUIKit"),
        .executableTarget(name: "SwiftUIKitGallery", dependencies: ["SwiftUIKit"], path: "Examples/Gallery"),
        .testTarget(name: "SwiftUIKitTests", dependencies: ["SwiftUIKit"]),
    ]
)
