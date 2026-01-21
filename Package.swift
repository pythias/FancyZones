// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FancyZonesMac",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "FancyZonesMacApp", targets: ["FancyZonesMacApp"])
    ],
    targets: [
        .executableTarget(
            name: "FancyZonesMacApp",
            path: "Sources/FancyZonesMacApp"
        )
    ]
)
