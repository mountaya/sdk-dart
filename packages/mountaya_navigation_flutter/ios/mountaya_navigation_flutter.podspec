# The CocoaPods form of the plugin's iOS side, beside the Swift package in mountaya_navigation_flutter/. Both
# build the same sources and carry the same privacy manifest.
Pod::Spec.new do |s|
  s.name             = 'mountaya_navigation_flutter'
  s.version          = '0.2.0'
  s.summary          = "The device's location and speech for Mountaya's navigation engine on iOS."
  s.description      = <<-DESC
The device's location and speech for Mountaya's navigation engine on iOS. It reads the platform and decides nothing: every rule is the Dart package's.
                       DESC
  s.homepage         = 'https://github.com/mountaya/sdk-dart'
  s.license          = { :file => '../LICENSE' }
  s.author           = 'Mountaya'
  s.source           = { :path => '.' }
  s.source_files     = 'mountaya_navigation_flutter/Sources/mountaya_navigation_flutter/**/*.swift'
  s.resource_bundles = { 'mountaya_navigation_flutter_privacy' => ['mountaya_navigation_flutter/Sources/mountaya_navigation_flutter/PrivacyInfo.xcprivacy'] }
  s.dependency 'Flutter'
  s.frameworks       = 'CoreLocation', 'AVFoundation'
  # The floor: CLLocationManager's authorizationStatus and accuracyAuthorization, read as instance properties, are the newest API this plugin calls.
  s.platform         = :ios, '14.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
