import 'package:meta/meta.dart';

import '../../errors/contracts/mountaya_exception.dart';
import '../rules/has_url_scheme.dart';

/// Where the client sends each surface's requests (`transport.base-urls`).
///
/// Each surface has its own origin, and each is overridden on its own: pointing the Data API at a
/// proxy leaves the Map Studio API and the Tile API where they were. An origin may carry a path of
/// its own, such as a proxy's prefix, which every request's path follows.
@immutable
final class BaseUrls {
  /// The origins given, each surface left out taking its default.
  ///
  /// Each is an absolute address: one with no scheme, a path such as `/tiles` or a host alone such
  /// as `tiles.example.com`, names a place only against a page's own origin, which an app and a
  /// server have none of, so it is refused with `ConfigurationException` as the origins are built.
  BaseUrls({Uri? rest, Uri? tiles, Uri? data})
    : rest =
          _absolute(rest, "The Map Studio API's", _defaultRest) ?? _defaultRest,
      tiles =
          _absolute(tiles, "The Tile API's", _defaultTiles) ?? _defaultTiles,
      data = _absolute(data, "The Data API's", _defaultData) ?? _defaultData;

  static final Uri _defaultRest = Uri.parse('https://api.mountaya.com');

  static final Uri _defaultTiles = Uri.parse('https://tiles.mountaya.com');

  static final Uri _defaultData = Uri.parse('https://data.mountaya.com');

  /// The origins Mountaya serves its public surfaces from, each read as `BaseUrls.standard.rest`.
  static final BaseUrls standard = BaseUrls();

  /// The Map Studio API's origin.
  final Uri rest;

  /// The Tile API's origin.
  final Uri tiles;

  /// The Data API's origin.
  final Uri data;

  @override
  bool operator ==(Object other) =>
      other is BaseUrls &&
      other.rest == rest &&
      other.tiles == tiles &&
      other.data == data;

  @override
  int get hashCode => Object.hash(rest, tiles, data);

  @override
  String toString() => 'BaseUrls(rest: $rest, tiles: $tiles, data: $data)';
}

/// [origin] where it is an absolute address, `null` where it is left out, and a refusal where it
/// has no scheme, naming the surface's default as [standard].
///
/// The refusal never quotes the address, which may carry a credential of its own.
Uri? _absolute(Uri? origin, String surface, Uri standard) {
  if (origin == null || hasUrlScheme(origin.toString())) return origin;
  throw ConfigurationException(
    '$surface base URL has no scheme, so it names a place only against a page, and a client has '
    'none: pass an absolute address, such as `$standard`.',
  );
}
