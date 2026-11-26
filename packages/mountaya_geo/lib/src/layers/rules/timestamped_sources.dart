import 'dart:convert';

import '../contracts/layers.dart';
import '../contracts/overlay_kind.dart';
import '../contracts/timestamped_source.dart';
import 'find_overlay.dart';

/// The query parameter a server reads the instant of a stamped tile from.
const String tileTimestampParameter = 'timestamp';

/// A scheme opening an address: a letter, then letters, digits, `+`, `-` or
/// `.`, then `:`.
final RegExp _scheme = RegExp(r'^[A-Za-z][A-Za-z0-9+.-]*:');

/// The tile addresses a map asks again for [instant]
/// (`geo.layers.tile-timestamp`): those of the classic overlay [overlay]
/// names, where the catalogue says the server resolves its time,
/// `capabilities.server.timestamp`, each of its sources in its order, every
/// address carrying the instant as its [tileTimestampParameter] parameter.
///
/// The overlay is looked up among [catalogue]'s classic categories alone,
/// every category but the enrichment one, the first carrying the slug
/// (`findOverlay`), so an enrichment the server stamps is never asked again,
/// nor the itineraries and the zones a map always draws. None is answered
/// where no overlay is selected, where none carries the slug, and where the
/// server does not resolve the overlay's time, a time the client resolves on
/// data it holds included.
///
/// The instant is written in UTC to the millisecond, as
/// `2026-03-14T09:26:53.900Z` writes it, percent-encoded as a query
/// component, its colons as `%3A`. An address is edited as text, never parsed
/// and written again: the fragment from its first `#` and the query from the
/// first `?` before it are set apart, the query split at each `&`, and a pair
/// is the parameter where its name, the text before its first `=` or the
/// whole pair, decodes to `timestamp` once `+` is read as a space and each
/// percent escape as the UTF-8 byte it names, a name that does not decode
/// naming another parameter. The parameter takes the place of the first such
/// pair, or is appended after every other pair; every other such pair and
/// every empty pair is dropped; and the path, its `{z}`, `{x}` and `{y}`
/// braces, the fragment and every other pair are kept byte for byte, so a
/// signature over them still verifies. An address with no scheme is kept as
/// it is.
List<TimestampedSource> timestampedSources(
  Layers catalogue,
  String? overlay,
  DateTime instant,
) {
  if (overlay == null) return const [];
  final found = findOverlay(catalogue, overlay, kind: OverlayKind.classic);
  if (found == null || !found.capabilities.server.timestamp) return const [];
  final pair =
      '$tileTimestampParameter=${Uri.encodeComponent(_written(instant))}';
  return [
    for (final source in found.sources)
      TimestampedSource(
        sourceId: source.id,
        tiles: [for (final address in source.tiles) _stamped(address, pair)],
      ),
  ];
}

/// [address] carrying [pair] as its timestamp, edited as text, or as it is
/// where it states no scheme.
String _stamped(String address, String pair) {
  if (!_scheme.hasMatch(address)) return address;
  final hash = address.indexOf('#');
  final fragment = hash < 0 ? '' : address.substring(hash);
  final beforeFragment = hash < 0 ? address : address.substring(0, hash);
  final question = beforeFragment.indexOf('?');
  final path = question < 0
      ? beforeFragment
      : beforeFragment.substring(0, question);
  final pairs = <String>[];
  var isPlaced = false;
  if (question >= 0) {
    for (final part in beforeFragment.substring(question + 1).split('&')) {
      if (part.isEmpty) continue;
      if (_isTimestamp(part)) {
        if (!isPlaced) pairs.add(pair);
        isPlaced = true;
        continue;
      }
      pairs.add(part);
    }
  }
  if (!isPlaced) pairs.add(pair);
  return '$path?${pairs.join('&')}$fragment';
}

/// Whether the query pair [part] names the timestamp: its name, the text
/// before its first `=`, decoded as a query component.
bool _isTimestamp(String part) {
  final equals = part.indexOf('=');
  final name = equals < 0 ? part : part.substring(0, equals);
  return _decoded(name) == tileTimestampParameter;
}

/// [name] decoded as a query component, `+` read as a space and each percent
/// escape as the UTF-8 byte it names, or `null` where an escape is no escape
/// or the bytes are no UTF-8.
String? _decoded(String name) {
  final runes = name.runes.toList();
  final bytes = <int>[];
  for (var at = 0; at < runes.length; at++) {
    final rune = runes[at];
    if (rune == 0x25) {
      if (at + 2 >= runes.length) return null;
      final high = _hexValue(runes[at + 1]);
      final low = _hexValue(runes[at + 2]);
      if (high == null || low == null) return null;
      bytes.add(high * 16 + low);
      at += 2;
    } else if (rune == 0x2B) {
      bytes.add(0x20);
    } else {
      bytes.addAll(utf8.encode(String.fromCharCode(rune)));
    }
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return null;
  }
}

/// The value of the hexadecimal digit [rune], or `null` where it is none.
int? _hexValue(int rune) {
  if (rune >= 0x30 && rune <= 0x39) return rune - 0x30;
  if (rune >= 0x41 && rune <= 0x46) return rune - 0x41 + 10;
  if (rune >= 0x61 && rune <= 0x66) return rune - 0x61 + 10;
  return null;
}

/// [instant] in UTC to the millisecond, `2026-03-14T09:26:53.900Z`, a year
/// outside 0 to 9999 written with its sign and six digits, as ISO 8601's
/// expanded form and ECMAScript's `toISOString` write it.
String _written(DateTime instant) {
  final utc = instant.toUtc();
  final year = utc.year;
  final yearText = year >= 0 && year <= 9999
      ? year.toString().padLeft(4, '0')
      : '${year < 0 ? '-' : '+'}${year.abs().toString().padLeft(6, '0')}';
  return '$yearText-${_two(utc.month)}-${_two(utc.day)}'
      'T${_two(utc.hour)}:${_two(utc.minute)}:${_two(utc.second)}'
      '.${utc.millisecond.toString().padLeft(3, '0')}Z';
}

String _two(int value) => value.toString().padLeft(2, '0');
