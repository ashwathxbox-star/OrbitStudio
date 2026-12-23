// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OrbitStudio",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "OrbitStudio", targets: ["OrbitStudio"])],
    targets: [.executableTarget(name: "OrbitStudio")]
)
