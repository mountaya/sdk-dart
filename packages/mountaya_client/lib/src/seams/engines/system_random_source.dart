import 'dart:math';

import 'package:meta/meta.dart';

import '../contracts/random_source.dart';

/// The platform's [RandomSource]: `Random.secure()` for the keys, and for the draws where the
/// runtime has a cryptographic source.
///
/// A runtime with no cryptographic source makes `Random.secure()` throw `UnsupportedError`; there
/// a key is `null`, so the write goes out with none, and a draw comes from `Random()`, since a
/// wait's jitter needs no secrecy.
///
/// It is the client's own default, and no library a consumer imports publishes it, as neither native
/// SDK does: a host hands `Mountaya` a source of its own through `random:`.
@internal
final class SystemRandomSource implements RandomSource {
  /// The platform's source.
  factory SystemRandomSource() {
    final secure = _secureOrNone();
    return SystemRandomSource._(secure, secure ?? Random());
  }

  SystemRandomSource._(this._secure, this._draws);

  final Random? _secure;
  final Random _draws;

  @override
  double unitDraw() => _draws.nextDouble();

  @override
  String? cryptographicUuid() {
    final secure = _secure;
    if (secure == null) return null;
    final bytes = List<int>.generate(16, (_) => secure.nextInt(256));
    return formatUuidVersion4(bytes);
  }

  static Random? _secureOrNone() {
    try {
      return Random.secure();
    } on UnsupportedError {
      return null;
    }
  }
}

/// Returns sixteen random [bytes] as a version 4 UUID, in its lowercase canonical form: the version
/// nibble set to 4 and the variant bits to RFC 9562's.
String formatUuidVersion4(List<int> bytes) {
  if (bytes.length != 16) {
    throw ArgumentError.value(bytes, 'bytes', 'a UUID is sixteen bytes');
  }
  final set = [...bytes];
  set[6] = (set[6] & 0x0f) | 0x40;
  set[8] = (set[8] & 0x3f) | 0x80;
  final hex = set.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
