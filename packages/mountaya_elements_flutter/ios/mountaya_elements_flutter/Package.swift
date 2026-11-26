// swift-tools-version: 5.9

// The Swift package form of the plugin's iOS side, which Flutter builds by default; the podspec
// beside this directory is the CocoaPods form of the same sources.

import PackageDescription

let package = Package(
  name: "mountaya_elements_flutter",
  platforms: [
    // The floor: maplibre_gl, which this package depends on, takes this floor.
    .iOS("15.5")
  ],
  products: [
    .library(name: "mountaya-elements-flutter", targets: ["mountaya_elements_flutter"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework"),
    // MapLibre's network configuration, whose delegate the request hook is: the package maplibre_gl
    // links, named at the address it names it by and in the range its exact pin lies in, so an app
    // links one MapLibre. The podspec names the same range.
    .package(
      url: "https://github.com/maplibre/maplibre-gl-native-distribution.git", "7.0.0"..<"8.0.0"),
  ],
  targets: [
    .target(
      name: "mountaya_elements_flutter",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework"),
        .product(name: "MapLibre", package: "maplibre-gl-native-distribution"),
      ],
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    )
  ]
)
