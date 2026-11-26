// swift-tools-version: 5.9

// The Swift package form of the plugin's iOS side, which Flutter builds by default; the podspec
// beside this directory is the CocoaPods form of the same sources.

import PackageDescription

let package = Package(
  name: "mountaya_navigation_flutter",
  platforms: [
    // The floor: CLLocationManager's authorizationStatus and accuracyAuthorization, read as instance properties, are the newest API this plugin calls.
    .iOS("14.0")
  ],
  products: [
    .library(name: "mountaya-navigation-flutter", targets: ["mountaya_navigation_flutter"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .target(
      name: "mountaya_navigation_flutter",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework")
      ],
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    )
  ]
)
