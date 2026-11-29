// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PlayportCore",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "PlayportCore", targets: ["PlayportCore"])
    ],
    targets: [
        .target(name: "PlayportCore", resources: [.copy("Resources/BEACON.COM")]),
        .testTarget(name: "PlayportCoreTests", dependencies: ["PlayportCore"])
    ]
)
