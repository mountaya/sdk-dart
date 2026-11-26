import 'package:flutter/services.dart';

import '../pigeon/messages.g.dart';

/// The link opener that opens an address in the app the device opens that kind of address in,
/// over the plugin's native side: a view intent on Android and `UIApplication.open` on iOS, as
/// the native SDKs' elements open a credit's link and a place's card its links.
///
/// It opens what it is handed: the widget asking has read the address, a web address for a
/// credit, a web, phone or email address for a place, and the native side decides nothing about
/// it. It answers whether an app took the address, and answers `false`, throwing nothing, where
/// none did, where the platform refused, or where no native side answers, as under
/// `flutter test`.
final class DeviceLinkOpener {
  /// An opener over the plugin's native side.
  DeviceLinkOpener() : _api = LinkHostApi();

  final LinkHostApi _api;

  /// Asks the device to open [address], answering whether an app took it.
  Future<bool> open(String address) async {
    try {
      return await _api.openUrl(address);
    } on PlatformException {
      return false;
    }
  }
}
