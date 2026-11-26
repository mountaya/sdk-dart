import '../model/unit.dart';
import 'printed_files.dart';

/// Prints the two libraries every run prints alike, whatever the model says: the wire helpers the
/// printed types read and write their JSON through, and the URL template a map reads a route
/// from.
///
/// They are printed rather than written by hand so the generated directory holds nothing a person
/// edits, and `generate:check` holds them with the rest.
void printRuntime(PrintedFiles files) {
  files.write(
    Unit.core.at('lib/src/generated/wire.dart'),
    '${files.header}\n$_wire',
  );
  files.write(
    Unit.core.at('lib/src/generated/url_template.dart'),
    '${files.header}\n$_urlTemplate',
  );
}

const String _wire = r'''
/// The wire helpers every printed type reads and writes its JSON through.
///
/// A reader takes a value as `jsonDecode` answered it and throws a [core.FormatException]
/// naming where a value does not read, which the transport reports as the base
/// `ApiException`, and a writer refuses a value no request may carry with a
/// `ConfigurationException`. Every call is static: nothing goes through `jsonEncode`'s
/// dynamic hook.
library;

import 'dart:core' as core;
import 'dart:typed_data' as typed_data;

import '../dates/dates.dart' as dates;
import '../dates/rules/format_timestamp.dart' as dates;
import '../errors/errors.dart' as errors;
import '../geojson/contracts/geojson.dart' as rfc7946;
import '../transport/contracts/url.dart' as rfc3986;
import '../transport/rules/has_url_scheme.dart' as urls;

/// Reads a JSON object.
core.Map<core.String, core.Object?> object(core.Object? json) {
  if (json is core.Map<core.String, core.Object?>) return json;
  throw core.FormatException('expected an object, found ${_kind(json)}');
}

/// Reads the value at [key], which must be present, through [read].
T field<T>(
  core.Map<core.String, core.Object?> map,
  core.String key,
  T Function(core.Object?) read,
) {
  if (!map.containsKey(key)) throw core.FormatException('$key: missing');
  return _at(key, () => read(map[key]));
}

/// Reads the value at [key] through [read], or answers `null` where it is absent or null.
T? fieldOrNull<T extends core.Object>(
  core.Map<core.String, core.Object?> map,
  core.String key,
  T Function(core.Object?) read,
) {
  final value = map[key];
  if (value == null) return null;
  return _at(key, () => read(value));
}

/// Reads a string.
core.String string(core.Object? json) {
  if (json is core.String) return json;
  throw core.FormatException('expected a string, found ${_kind(json)}');
}

/// Reads an integer: a number with no fraction, which fails the decode where it has one.
core.int integer(core.Object? json) {
  if (json is core.int) return json;
  if (json is core.double && json.isFinite && json == json.truncateToDouble()) {
    return json.toInt();
  }
  throw core.FormatException('expected an integer, found ${_kind(json)}');
}

/// Reads a number as JSON gives it, an `int` or a `double`, as a `double`.
core.double number(core.Object? json) {
  if (json is core.num) return json.toDouble();
  throw core.FormatException('expected a number, found ${_kind(json)}');
}

/// Reads a boolean.
core.bool boolean(core.Object? json) {
  if (json is core.bool) return json;
  throw core.FormatException('expected a boolean, found ${_kind(json)}');
}

/// Reads the open JSON value, as it arrived.
core.Object? any(core.Object? json) => json;

/// Reads an object the contract leaves open, as it arrived: nothing inside it is coerced.
core.Map<core.String, core.Object?> openMap(core.Object? json) => object(json);

/// Reads an object the contract leaves open, or answers `null` where none arrived.
core.Map<core.String, core.Object?>? openMapOrNull(core.Object? json) =>
    json == null ? null : object(json);

/// Reads a value the contract declares a date-time, through the contract's anchored rule, as
/// a `DateTime` in UTC; a value the anchor refuses fails the decode.
core.DateTime dateTime(core.Object? json) {
  final text = string(json);
  final instant = dates.parseTimestamp(text);
  if (instant == null) {
    throw core.FormatException(
      '`$text` is no timestamp: the contract declares a full ISO 8601 date and '
      'time with a zone here',
    );
  }
  return instant;
}

/// Writes [value] as a request writes a timestamp.
core.String writeDateTime(core.DateTime value) => dates.formatTimestamp(value);

/// Reads a web address as the text the wire sent, whatever it holds: one with no scheme, and one
/// `Uri` would write otherwise, are kept as sent and never fail the decode.
rfc3986.Url url(core.Object? json) => rfc3986.Url(string(json));

/// Writes [value] as a request writes a web address, as its text, and refuses one with no
/// scheme, a path or a host alone, with a `ConfigurationException` before any request: a scheme,
/// a colon and at least one more character, none a line break.
core.String writeUrl(rfc3986.Url value) {
  final text = value.text;
  if (!urls.hasUrlScheme(text)) {
    throw errors.ConfigurationException(
      '`$text` is not a URL: a URL starts with a scheme, such as `https:`.',
    );
  }
  return text;
}

/// Refuses bytes, which travel in a form's part and in no JSON value.
typed_data.Uint8List bytes(core.Object? json) => throw core.FormatException(
  'bytes travel in no JSON value, found ${_kind(json)}',
);

/// Reads a GeoJSON geometry.
rfc7946.GeoJsonGeometry geometry(core.Object? json) =>
    rfc7946.GeoJsonGeometry.fromJson(json);

/// Reads a GeoJSON geometry that must be a `T`.
T geometryOf<T extends rfc7946.GeoJsonGeometry>(core.Object? json) {
  final geometry = rfc7946.GeoJsonGeometry.fromJson(json);
  if (geometry is T) return geometry;
  throw core.FormatException('expected a $T, found a ${geometry.type}');
}

/// The reader of a JSON array, each item read through [read].
core.List<T> Function(core.Object?) listOf<T>(T Function(core.Object?) read) =>
    (json) {
      if (json is! core.List<core.Object?>) {
        throw core.FormatException('expected an array, found ${_kind(json)}');
      }
      return [
        for (var i = 0; i < json.length; i++) _at('[$i]', () => read(json[i])),
      ];
    };

/// The reader of a JSON object used as a map, each value read through [read].
core.Map<core.String, T> Function(core.Object?) mapOf<T>(
  T Function(core.Object?) read,
) =>
    (json) => {
      for (final core.MapEntry(:key, :value) in object(json).entries)
        key: _at(key, () => read(value)),
    };

/// The reader of a JSON object used as a map, each key read through [key] and each value
/// through [read].
core.Map<K, V> Function(core.Object?) mapKeysOf<K, V>(
  K Function(core.Object?) key,
  V Function(core.Object?) read,
) =>
    (json) => {
      for (final core.MapEntry(key: name, :value) in object(json).entries)
        key(name): _at(name, () => read(value)),
    };

/// The reader of a value that may be null, read through [read] where it is not.
T? Function(core.Object?) nullableOf<T extends core.Object>(
  T Function(core.Object?) read,
) =>
    (json) => json == null ? null : read(json);

/// The [keys] [map] holds, in the order [keys] names them.
core.Set<core.String> keysOf(
  core.Map<core.String, core.Object?> map,
  core.List<core.String> keys,
) => {
  for (final key in keys)
    if (map.containsKey(key)) key,
};

/// Answers what [read] reads, or `null` where it throws a [core.FormatException], which is how
/// a union with no discriminator tries its members in order.
T? attempt<T extends core.Object>(T Function() read) {
  try {
    return read();
  } on core.FormatException {
    return null;
  }
}

/// Answers [write] applied to [value], or `null` where it is null.
R? orNull<T extends core.Object, R>(T? value, R Function(T) write) =>
    value == null ? null : write(value);

/// Whether [a] and [b] hold the same contents: lists item by item, maps and sets whatever
/// their order, and anything else by `==`.
core.bool same(core.Object? a, core.Object? b) {
  if (core.identical(a, b)) return true;
  if (a is core.List<core.Object?> && b is core.List<core.Object?>) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!same(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is core.Map<core.Object?, core.Object?> &&
      b is core.Map<core.Object?, core.Object?>) {
    if (a.length != b.length) return false;
    for (final core.MapEntry(:key, :value) in a.entries) {
      if (!b.containsKey(key) || !same(value, b[key])) return false;
    }
    return true;
  }
  if (a is core.Set<core.Object?> && b is core.Set<core.Object?>) {
    return a.length == b.length && a.containsAll(b);
  }
  return a == b;
}

/// A hash of [value]'s contents, agreeing with [same].
core.int hashOf(core.Object? value) {
  if (value is core.List<core.Object?>) {
    return core.Object.hashAll(value.map(hashOf));
  }
  if (value is core.Map<core.Object?, core.Object?>) {
    return core.Object.hashAllUnordered([
      for (final core.MapEntry(:key, value: item) in value.entries)
        core.Object.hash(key, hashOf(item)),
    ]);
  }
  if (value is core.Set<core.Object?>) {
    return core.Object.hashAllUnordered(value.map(hashOf));
  }
  return value.hashCode;
}

/// A value assigned to a three-state property, `null` included, which a request sends.
final class Assigned<T> {
  /// The assignment of [value].
  const Assigned(this.value);

  /// The value assigned.
  final T value;

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Assigned<T> && same(other.value, value));

  @core.override
  core.int get hashCode => hashOf(value);
}

T _at<T>(core.String where, T Function() read) {
  try {
    return read();
  } on core.FormatException catch (error) {
    throw core.FormatException('$where: ${error.message}');
  }
}

core.String _kind(core.Object? json) => switch (json) {
  null => 'null',
  core.String() => 'a string',
  core.bool() => 'a boolean',
  core.num() => 'a number',
  core.List<core.Object?>() => 'an array',
  core.Map<core.Object?, core.Object?>() => 'an object',
  _ => 'a value',
};
''';

const String _urlTemplate = r'''
/// A route a map renderer fetches on its own, which no method binds.
library;

import 'dart:core' as core;

/// A route a map renderer fetches on its own: a tile, or the base map's style, TileJSON, sprite and
/// glyph documents (SPEC.md section 3).
///
/// The renderer reads it, never a caller who awaits it.
final class UrlTemplate {
  /// A route as the contract states it.
  const UrlTemplate({
    required this.operationId,
    required this.path,
    this.pathParameters = const [],
    this.queryParameters = const [],
    this.mediaTypes = const [],
  });

  /// The contract's `operationId` for the route.
  final core.String operationId;

  /// The path template, each parameter in braces, resolved against its surface's origin.
  final core.String path;

  /// The path's parameters, in the order the path names them.
  final core.List<core.String> pathParameters;

  /// The query parameters the route takes.
  final core.List<core.String> queryParameters;

  /// The media types the server answers in.
  final core.List<core.String> mediaTypes;

  /// Returns [path] with each placeholder [values] names replaced by its value, encoded as a
  /// path segment, and every other placeholder left as written, as a renderer's `{z}`, `{x}`
  /// and `{y}` are.
  core.String filled(core.Map<core.String, core.String> values) {
    var text = path;
    for (final core.MapEntry(:key, :value) in values.entries) {
      text = text.replaceAll('{$key}', core.Uri.encodeComponent(value));
    }
    return text;
  }
}
''';
