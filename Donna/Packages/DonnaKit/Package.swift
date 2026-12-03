// swift-tools-version:5.9
import PackageDescription
import Foundation

// Ein Package, ein Target pro Modul. Neue Module: Namen hier ergaenzen und
// unter Sources/<Name>/ einen Ordner anlegen.
let featureModules = [
    "FeatureToday", "FeatureVision", "FeatureFocus", "FeatureNotes",
    "FeatureTasks", "FeatureCalendar", "FeatureFitness", "FeatureFood",
    "FeatureLeisure", "FeaturePeople", "FeatureReading",
]

// DonnaCore ist reines Swift + Foundation ohne UI. Damit laesst sich die
// Logik auch ohne iOS-Simulator testen:
//   DONNA_CORE_ONLY=1 swift test
// (auf dem Mac im Ordner Packages/DonnaKit, unter Linux automatisch).
#if os(Linux)
let coreOnly = true
#else
let coreOnly = ProcessInfo.processInfo.environment["DONNA_CORE_ONLY"] != nil
#endif

let coreTargets: [Target] = [
    .target(name: "DonnaCore"),
    .testTarget(name: "DonnaCoreTests", dependencies: ["DonnaCore"]),
]

let uiTargets: [Target] = [
    .target(name: "DesignSystem", dependencies: ["DonnaCore"]),
    .target(name: "AssistantCore", dependencies: ["DonnaCore"]),
    .target(name: "VoiceCore", dependencies: ["DonnaCore"]),
] + featureModules.map {
    Target.target(name: $0, dependencies: ["DonnaCore", "DesignSystem"])
}

let package = Package(
    name: "DonnaKit",
    platforms: [.iOS(.v17)],
    products: coreOnly
        ? [.library(name: "DonnaCore", targets: ["DonnaCore"])]
        : [.library(
            name: "DonnaKit",
            targets: ["DonnaCore", "DesignSystem", "AssistantCore", "VoiceCore"] + featureModules
        )],
    targets: coreOnly ? coreTargets : coreTargets + uiTargets
)
