// swift-tools-version:5.5

import PackageDescription

let package = Package(
    name: "Maestra",
    platforms: [.iOS(.v15)],
    products: [
        .library(
            name: "Maestra",
            targets: ["Maestra"]),
        .library(
            name: "MaestraNotificationsService",
            targets: ["MaestraNotifications"]),
        .library(
            name: "MaestraNotificationsContent",
            targets: ["MaestraNotifications"])
    ],
    dependencies: [
    ],
    targets: [
        .target(
            name: "Maestra",
            dependencies: [
                "SDKVersionProvider",
                "MaestraLogger"
            ],
            path: "Maestra",
            exclude: ["Info.plist"],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .target(
            name: "MaestraNotifications",
            dependencies: ["SDKVersionProvider"],
            path: "MaestraNotifications",
            exclude:  ["Info.plist"],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .target(
            name: "SDKVersionProvider",
            path: "SDKVersionProvider"
        ),
        .target(
            name: "MaestraLogger",
            path: "MaestraLogger",
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
