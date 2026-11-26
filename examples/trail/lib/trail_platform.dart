/// What Trail asks of the device that Flutter reaches only through a plugin.
library;

import 'package:flutter/services.dart';

/// Trail's one method channel, `trail`, which the app's own Swift (`ios/Runner/AppDelegate.swift`)
/// and Kotlin (`android/.../MainActivity.kt`) answer: asking for when-in-use location access, and
/// keeping the screen awake while Trail navigates, both the app's to decide rather than the SDK's.
///
/// It needs no plugin and no dependency, and decides nothing. The device's time zone is the
/// elements package's to read, `deviceTimeZone()`.
///
/// A platform that does not answer, a host test's, is told as nothing done: no access asked for,
/// the screen left to its own timer.
abstract final class TrailPlatform {
  static const MethodChannel _channel = MethodChannel('trail');

  /// Asks for when-in-use location access where the traveller has not answered yet, and
  /// completes once they have; it asks nothing where they already answered, either way.
  static Future<void> requestLocationAccess() async {
    await _call<Object?>('requestLocationAccess');
  }

  /// Keeps the screen awake while [awake], and gives it back to its own timer otherwise.
  static Future<void> keepAwake({required bool awake}) async {
    await _call<Object?>('keepAwake', awake);
  }

  static Future<T?> _call<T>(String method, [Object? argument]) async {
    try {
      return await _channel.invokeMethod<T>(method, argument);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
