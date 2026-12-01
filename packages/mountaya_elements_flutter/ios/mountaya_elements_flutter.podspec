# The CocoaPods form of the plugin's iOS side, beside the Swift package in mountaya_elements_flutter/. Both
# build the same sources and carry the same privacy manifest.
Pod::Spec.new do |s|
  s.name             = 'mountaya_elements_flutter'
  s.version          = '0.2.0'
  s.summary          = "The device's geolocation, link opening and MapLibre's request hook for Mountaya's map elements on iOS."
  s.description      = <<-DESC
The device's geolocation, link opening and MapLibre's request hook for Mountaya's map elements on iOS. It reads the platform and decides nothing: every rule is the Dart package's.
                       DESC
  s.homepage         = 'https://github.com/mountaya/sdk-dart'
  s.license          = { :file => '../LICENSE' }
  s.author           = 'Mountaya'
  s.source           = { :path => '.' }
  s.source_files     = 'mountaya_elements_flutter/Sources/mountaya_elements_flutter/**/*.swift'
  s.resource_bundles = { 'mountaya_elements_flutter_privacy' => ['mountaya_elements_flutter/Sources/mountaya_elements_flutter/PrivacyInfo.xcprivacy'] }
  s.dependency 'Flutter'
  # MapLibre's network configuration, whose delegate the request hook is: the MapLibre maplibre_gl
  # links, in the range its exact pin lies in, so an app links one MapLibre. The Swift package names
  # the same range.
  s.dependency 'MapLibre', '~> 7.0'
  s.frameworks       = 'CoreLocation', 'QuartzCore', 'UIKit'
  # The floor: maplibre_gl, which this package depends on, takes this floor.
  s.platform         = :ios, '15.5'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
