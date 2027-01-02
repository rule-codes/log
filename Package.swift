// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "log",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Log",
            targets: ["Log"]
        ),
        .library(
            name: "Log Stream",
            targets: ["Log Stream"]
        ),
        .library(
            name: "Log Test Support",
            targets: ["Log Test Support"]
        ),
    ],
    traits: [
        .trait(
            name: "Stream",
            description: "Log Stream: a handler that writes each record as one line to a standard stream"
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/calendar",
            branch: "main",
            traits: [
                .trait(name: "Gregorian", condition: .when(traits: ["Stream"]))
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/clock",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-3339",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iso-9945",
            branch: "main",
            traits: [
                .trait(name: "Terminal", condition: .when(traits: ["Stream"]))
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/lock",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/microsoft-windows-32",
            branch: "main",
            traits: [
                .trait(name: "Clock", condition: .when(traits: ["Stream"])),
                .trait(name: "Terminal", condition: .when(traits: ["Stream"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/terminal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/path",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/source",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/text",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Log",
            dependencies: [
                .product(name: "Path", package: "path"),
                .product(name: "Source", package: "source"),
                .product(name: "Text", package: "text"),
            ]
        ),
        .target(
            name: "Log Stream",
            dependencies: [
                .target(name: "Log"),
                .product(name: "Source", package: "source", condition: .when(traits: ["Stream"])),
                .product(
                    name: "Byte",
                    package: "byte",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "Calendar",
                    package: "calendar",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "Calendar Gregorian",
                    package: "calendar",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "Cardinal",
                    package: "cardinal",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "Clock Concurrency",
                    package: "clock",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "IETF RFC 3339",
                    package: "ietf-rfc-3339",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "Lock",
                    package: "lock",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "Terminal",
                    package: "terminal",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "Time",
                    package: "time",
                    condition: .when(traits: ["Stream"])
                ),
                .product(
                    name: "ISO 9945 Kernel Terminal",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["Stream"])
                ),
                .product(
                    name: "ISO 9945 Kernel Time",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["Stream"])
                ),
                .product(
                    name: "Microsoft Windows 32 Kernel Terminal",
                    package: "microsoft-windows-32",
                    condition: .when(platforms: [.windows], traits: ["Stream"])
                ),
                .product(
                    name: "Microsoft Windows 32 Kernel Time",
                    package: "microsoft-windows-32",
                    condition: .when(platforms: [.windows], traits: ["Stream"])
                ),
            ]
        ),
        .target(
            name: "Log Test Support",
            dependencies: [
                .target(name: "Log")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Log Stream Tests",
            dependencies: [
                .target(name: "Log"),
                .target(name: "Log Stream"),
                .product(name: "Source", package: "source"),
            ]
        ),
        .testTarget(
            name: "Log Tests",
            dependencies: [
                .target(name: "Log"),
                .target(name: "Log Test Support"),
                .product(name: "Source", package: "source"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
