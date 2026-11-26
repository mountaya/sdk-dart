import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mountaya_client/mountaya_client.dart';
// ignore: implementation_imports
import 'package:mountaya_client/src/transport/engines/mountaya.dart'
    show ClientMapReads;
// ignore: implementation_imports
import 'package:mountaya_client/src/transport/rules/client_identity.dart';

import '../../map/contracts/map_request_rule.dart';

/// The header a publishable key is sent in, as the client sends it: what the
/// map's requests carry alone while a session token the client refuses is
/// held back.
const String _keyHeader = 'X-API-Key';

/// The header a share token is sent in, as the client sends it: what the
/// map's requests carry alone while a visitor's cookie the client refuses is
/// held back.
const String _shareHeader = 'X-Share-Token';

/// The header a request names its language in.
const String _languageHeader = 'Accept-Language';

/// The rules MapLibre's request hook applies to the requests the map makes
/// for itself, for a style, a tile, a sprite or a glyph, and the addresses
/// whose answers it reports (SPEC.md section 8).
///
/// The first rule is the client's: the requests to the Tile API's origin, its
/// pattern anchored to the origin the client is configured with and ended
/// where its path ends, so no host a style names is sent the credential, are
/// given the client's credential, its language and the SDK that makes them,
/// read as values through `Mountaya.mapRequestHeaders`. The app's own rules
/// follow it in the order the engine was given them, so a header one sets
/// stands over the client's. The hook reports the answers of 200 to 299, or
/// 304, to the addresses under the tile templates of the map's own sources,
/// each the template's text before its first `{`, which [report] hands over
/// as the sources change.
///
/// [start] sends the rules once. The client's headers are read again where
/// `Mountaya.mapHeaderChanges` tells of a change, and where [refresh] asks,
/// as a style is asked for and as the Tile API refuses a request, and the
/// rules are sent again only where what would be sent differs from what was.
/// A session token the client refuses at its read is never sent: the map's
/// requests carry the key alone until a token passes. Nor is a visitor's
/// cookie it refuses, one no header carries: they carry the share token alone
/// until a cookie passes. A read that throws otherwise, an app's cookie source
/// or session source that throws among them, blocks the map's requests to the
/// Tile API until a read answers, the failure held as [unreadable]: the
/// client's rule is sent as one that blocks every request it finds, which the
/// hook never sends and hears as a request that reached no answer, since a
/// request under the key alone would be answered with what the key alone
/// reads, and drawn as if nothing had failed (`map.events.access-refused`).
///
/// The client's headers the rules give are numbered, [credential], the number
/// moving on only as those headers change, and each sending hands the hook
/// the number with the rules, so an answer the hook carries it back with
/// tells which headers its request left under.
final class RequestRulesEngine {
  /// The rules for the map's requests through [client], [appRules] after the
  /// client's, sent with [send].
  RequestRulesEngine(
    Mountaya client, {
    required this.send,
    List<MapRequestRule> appRules = const [],
  }) : _client = client,
       _appRules = List.unmodifiable(appRules);

  final Mountaya _client;
  final List<MapRequestRule> _appRules;

  /// What hands MapLibre's request hook its rules, the patterns of the
  /// addresses whose answers it reports, the number of the client's headers
  /// the rules give, and whether the first rule, the client's, blocks every
  /// request it finds, replacing the last.
  final Future<void> Function(
    List<MapRequestRule> rules,
    List<RegExp> reported,
    int credential,
    bool blocks,
  )
  send;

  List<MapRequestRule>? _sent;
  List<String>? _sentPrefixes;
  bool? _sentBlocks;
  List<String> _prefixes = const [];
  Map<String, String>? _sentClient;
  bool _sentClientBlocks = false;
  int _credential = 0;
  Object? _unreadable;
  Future<void> _held = Future<void>.value();
  StreamSubscription<void>? _changes;
  bool _started = false;
  bool _closed = false;

  /// The number of the client's headers the rules sent last give, its
  /// credential among them: 0 before the first sending, and moved on by one
  /// each time a sending gives other headers than the one before it.
  int get credential => _credential;

  /// A future that completes once the hook holds the rules sent last, or at
  /// once where none were sent or their sending failed.
  Future<void> get held => _held;

  /// What the last read of the client's headers threw, where it threw
  /// otherwise than refusing what the client read, or `null` where it
  /// answered: while it is held, the client's rule blocks every request to
  /// the Tile API, which never leaves for want of a credential.
  Object? get unreadable => _unreadable;

  /// The pattern of the Tile API's origin: escaped, anchored at the start of
  /// the address and ended where the origin's path ends.
  RegExp get tileOrigin {
    final tiles = _client.baseUrls.tiles;
    var prefix = '${tiles.scheme}://${tiles.authority}${tiles.path}';
    while (prefix.endsWith('/')) {
      prefix = prefix.substring(0, prefix.length - 1);
    }
    return RegExp('^${RegExp.escape(prefix)}(?:[/?#]|\$)');
  }

  /// The rules the hook applies now: the client's, then the app's.
  List<MapRequestRule> get rules => [
    MapRequestRule(pattern: tileOrigin, headers: _clientHeaders()),
    ..._appRules,
  ];

  /// The patterns of the addresses whose answers of 200 to 299, or 304, the
  /// hook reports: the start of each address under a prefix [report] handed.
  List<RegExp> get reported => [
    for (final prefix in _prefixes) RegExp('^${RegExp.escape(prefix)}'),
  ];

  /// Sends the rules once, and follows the client's changes from then on
  /// until [close]; completes once the hook holds them.
  Future<void> start() {
    if (_closed) return Future.value();
    _started = true;
    _changes ??= _client.mapHeaderChanges.listen((_) {
      final sending = _sendIfChanged();
      if (sending != null) unawaited(sending);
    });
    return _sendIfChanged() ?? Future.value();
  }

  /// Reads the client's headers again and hands the hook the rules they make
  /// where those differ from the ones it holds: answers `null` where nothing
  /// changed, and otherwise a future that completes once the hook holds the new
  /// ones.
  ///
  /// Before [start], and after [close], it sends nothing.
  Future<void>? refresh() {
    if (!_started) return null;
    return _sendIfChanged();
  }

  /// Hands over [prefixes], the tile templates' text before their first `{`
  /// of the sources the map draws, whose successes the hook reports, where
  /// they changed.
  void report(List<String> prefixes) {
    if (listEquals(prefixes, _prefixes)) return;
    _prefixes = List.unmodifiable(prefixes);
    if (!_started) return;
    final sending = _sendIfChanged();
    if (sending != null) unawaited(sending);
  }

  /// Stops following the client's changes.
  ///
  /// The native side keeps the rules for the map until the map lets go of the
  /// hook.
  void close() {
    if (_closed) return;
    _closed = true;
    unawaited(_changes?.cancel());
    _changes = null;
  }

  Future<void>? _sendIfChanged() {
    if (_closed) return null;
    final next = rules;
    final prefixes = _prefixes;
    final blocks = _unreadable != null;
    if (_sameRules(_sent, next) &&
        listEquals(_sentPrefixes, prefixes) &&
        _sentBlocks == blocks) {
      return null;
    }
    // The client's rule comes first: its headers are the client's.
    final client = next.first.headers;
    if (!mapEquals(client, _sentClient) || _sentClientBlocks != blocks) {
      _sentClient = client;
      _sentClientBlocks = blocks;
      _credential += 1;
    }
    _sent = next;
    _sentPrefixes = prefixes;
    _sentBlocks = blocks;
    return _held = _deliver(next, _credential, blocks);
  }

  Future<void> _deliver(
    List<MapRequestRule> next,
    int credential,
    bool blocks,
  ) async {
    try {
      await send(next, reported, credential, blocks);
    } on Object {
      // A hook gone before the call landed holds nothing: the next change
      // sends them again.
      _sent = null;
      _sentPrefixes = null;
      _sentBlocks = null;
    }
  }

  /// The client's headers for a request to the Tile API, or, where what the
  /// client read now is refused, the key alone while it is the session token
  /// and the share token alone while it is the visitor's cookie, with the
  /// language and the SDK that makes the request.
  ///
  /// A read that throws another way, an app's cookie source or session source
  /// that throws among them, gives no credential at all, the language and the
  /// SDK alone, and is held as [unreadable] until a read answers: a throw here
  /// would leave the map with no rules, its style never asked for and nothing
  /// told.
  Map<String, String> _clientHeaders() {
    try {
      final headers =
          _client.mapRequestHeaders(_client.baseUrls.tiles) ?? const {};
      _unreadable = null;
      return headers;
    } on ConfigurationException {
      _unreadable = null;
      return {
        if (_client.credential case PublishableCredential(:final key))
          _keyHeader: key,
        if (_client.credential case ShareCredential(:final token))
          _shareHeader: token,
        ..._uncredited(),
      };
    } on Object catch (failure) {
      _unreadable = failure;
      return _uncredited();
    }
  }

  /// The headers a request to the Tile API carries beside a credential: the
  /// client's language and the SDK that makes the request.
  Map<String, String> _uncredited() => {
    _languageHeader: _client.language ?? '*',
    clientIdentityHeader: clientIdentity,
  };

  @override
  String toString() =>
      'RequestRulesEngine(tileOrigin: ${tileOrigin.pattern}, '
      'appRules: ${_appRules.length})';
}

bool _sameRules(List<MapRequestRule>? a, List<MapRequestRule> b) {
  if (a == null || a.length != b.length) return false;
  for (var index = 0; index < b.length; index += 1) {
    if (a[index] != b[index]) return false;
  }
  return true;
}
