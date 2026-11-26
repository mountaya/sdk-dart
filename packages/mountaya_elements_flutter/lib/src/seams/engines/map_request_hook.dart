import 'dart:async';

import 'package:flutter/services.dart';

import '../../map/contracts/map_request_rule.dart';
import '../contracts/request_answer.dart';
import '../pigeon/messages.g.dart';

/// MapLibre's one request hook, reached over the plugin's native side, which
/// holds it for the process: interceptors on the client MapLibre fetches with
/// on Android, and the delegate of its network configuration on iOS (SPEC.md
/// section 8).
///
/// Every request MapLibre makes for itself, for a style, a tile, a sprite or a
/// glyph, passes through it.
///
/// Every live map holds it under a number of its own, and the native side
/// gives a request the headers of the map that held it last among those one
/// of whose rules finds its address, so the credentials of two maps never mix.
/// The native side reads the platform and decides nothing: it applies the
/// rules Dart hands it and reports what it hears, at most once a frame and in
/// the order it heard it: each answer of 400 or more, each request that
/// reached no answer where the platform hears one, a request a rule blocked
/// among them, each answer of 200 to 299, or 304, to an address one of a map's
/// reported patterns finds, and each answer holding a TileJSON's credit, with
/// the number of the map whose rules gave the request its headers and the
/// number of the client's headers they gave. A request MapLibre withdrew is no
/// answer and is never reported.
///
/// Each answer is told to every live map that claims its address, a map's
/// sources' tile templates or its style's directory holding it, and where no
/// map claims it to the one live map where one alone is live; it is dropped
/// where several are. An answer holding a TileJSON's credit is told to every
/// live map. Each is judged once for all of them: stale where the
/// number of the client's headers its request left under is not the one the
/// map that signed it gives now, or gave last where that map let go since,
/// since with two maps on one client the later map's rules sign the earlier
/// map's requests, which numbers its client's headers apart. What each answer
/// means beyond that is the renderer's to read. Where no native side answers,
/// as under `flutter test`, nothing is hooked, nothing is reported and nothing
/// is thrown.
final class MapRequestHook {
  /// A hook over the plugin's native side, reached through [binaryMessenger],
  /// the app's own where it is `null`.
  MapRequestHook({BinaryMessenger? binaryMessenger})
    : _api = MapRequestHostApi(binaryMessenger: binaryMessenger),
      _binaryMessenger = binaryMessenger;

  /// The process's one hook, which every map an app shows holds.
  static final MapRequestHook shared = MapRequestHook();

  final MapRequestHostApi _api;
  final BinaryMessenger? _binaryMessenger;

  /// Every map holding the hook, in the order each first held it: the last is
  /// the map that held it last.
  final List<_Hold> _holds = [];

  /// The number of the client's headers the rules of each map that let go of
  /// the hook gave last, by the map's number, the oldest first: an answer to a
  /// request such a map signed may arrive after it let go.
  ///
  /// At most [_retiredLimit] are kept.
  final Map<int, int> _retired = {};

  /// The number the next map to hold the hook is given.
  int _next = 1;

  bool _isHearing = false;

  /// Hands the hook the rules of [owner], a map: [rules] applied to every
  /// request whose address the map's rules win, in order, and [reported], the
  /// patterns of the addresses whose answers of 200 to 299, or 304, are
  /// reported beside every failure, each answer the map claims, or the one live
  /// map is told, handed to [heard].
  ///
  /// [credential] is the number the map gave the client's headers the rules
  /// give, which each answer to a request the map's rules gave its headers
  /// carries back, and which every answer is judged against from now on.
  /// [claims] says whether the map claims an address, and claims none where it
  /// is `null`.
  ///
  /// Where [blocksFirst], the first rule, the client's, blocks every request it
  /// finds: the native side never sends one, and hears it as a request that
  /// reached no answer. A map holding the hook for the first time holds it
  /// last; one that holds it already keeps its place, its rules replaced. The
  /// future completes once the native side holds them.
  Future<void> apply(
    Object owner,
    List<MapRequestRule> rules,
    List<RegExp> reported,
    void Function(List<RequestAnswer> answers) heard, {
    int credential = 0,
    bool Function(String url)? claims,
    bool blocksFirst = false,
  }) async {
    _hear();
    final held = _holds.indexWhere((each) => identical(each.owner, owner));
    final _Hold hold;
    if (held < 0) {
      hold = _Hold(owner, _next, rules, reported, heard, claims, credential);
      _next += 1;
      _holds.add(hold);
    } else {
      hold = _holds[held]
        ..rules = rules
        ..reported = reported
        ..heard = heard
        ..claims = claims
        ..credential = credential;
    }
    await _guarded(
      _api.setRules(
        hold.number,
        credential,
        [
          for (final (index, rule) in hold.rules.indexed)
            MapHeaderRuleMessage(
              pattern: _platformPattern(rule.pattern),
              headers: rule.headers,
              blocks: blocksFirst && index == 0,
            ),
        ],
        [for (final pattern in hold.reported) _platformPattern(pattern)],
      ),
    );
  }

  /// Lets go of the hook for [owner], which is told nothing from then on.
  ///
  /// Where no map of the process holds it any more, the native side gives
  /// MapLibre back what it fetched with before and applies no rule.
  void release(Object owner) {
    final held = _holds.indexWhere((each) => identical(each.owner, owner));
    if (held < 0) return;
    final hold = _holds.removeAt(held);
    _retired[hold.number] = hold.credential;
    if (_retired.length > _retiredLimit) _retired.remove(_retired.keys.first);
    unawaited(_guarded(_api.release(hold.number)));
  }

  @override
  String toString() => 'MapRequestHook(maps: ${_holds.length})';

  void _hear() {
    if (_isHearing) return;
    _isHearing = true;
    // A Dart side starting afresh, after a hot restart, first lets go of the
    // maps the one before it held, whose numbers its own would reuse. The
    // channel delivers its messages in the order they were sent, so the first
    // map's rules land after it.
    unawaited(_guarded(_api.releaseAll()));
    MapRequestFlutterApi.setUp(
      _Answers(_answered),
      binaryMessenger: _binaryMessenger,
    );
  }

  void _answered(List<MapAnswerMessage> answers) {
    if (_holds.isEmpty || answers.isEmpty) return;
    final holds = [..._holds];
    final told = {for (final hold in holds) hold: <RequestAnswer>[]};
    for (final message in answers) {
      // A TileJSON's credit is told to every live map: a style names its
      // sources' TileJSONs, which no map knows before its style loads, and a
      // map keeps the credit of the addresses its style names alone.
      final claiming = message.attribution != null
          ? holds
          : [
              for (final hold in holds)
                if (hold.claims?.call(message.url) ?? false) hold,
            ];
      if (claiming.isEmpty && holds.length == 1) claiming.add(holds.single);
      if (claiming.isEmpty) continue;
      // Judged by the map that signed the request, whichever map hears it:
      // each map numbers its client's headers apart.
      final answer = RequestAnswer(
        message.url,
        message.status,
        isSuperseded: _isSuperseded(message),
        attribution: message.attribution,
      );
      for (final hold in claiming) {
        told[hold]?.add(answer);
      }
    }
    for (final hold in holds) {
      final heard = told[hold];
      if (heard == null || heard.isEmpty || !_holds.contains(hold)) continue;
      hold.heard(heard);
    }
  }

  /// Whether the request [message] answers left under headers the map whose
  /// rules gave them no longer gives: the number of the client's headers it
  /// left under is not the one that map's rules give now, or gave last where it
  /// let go of the hook since.
  ///
  /// An answer naming no map, or one whose map this side does not know, is
  /// judged by no number.
  bool _isSuperseded(MapAnswerMessage message) {
    final (map, sentUnder) = (message.map, message.credential);
    if (map == null || sentUnder == null) return false;
    final signer = _holds.where((each) => each.number == map).firstOrNull;
    final current = signer?.credential ?? _retired[map];
    return current != null && current != sentUnder;
  }
}

/// The most maps that let go of the hook whose last number is kept for the
/// answers still on their way to their requests.
const int _retiredLimit = 64;

/// A map's hold on the hook: its number, its rules, the patterns it asked to
/// hear, where what the hook hears is handed, what it claims and the number
/// of the client's headers its rules give now.
final class _Hold {
  _Hold(
    this.owner,
    this.number,
    this.rules,
    this.reported,
    this.heard,
    this.claims,
    this.credential,
  );

  final Object owner;
  final int number;
  List<MapRequestRule> rules;
  List<RegExp> reported;
  void Function(List<RequestAnswer> answers) heard;
  bool Function(String url)? claims;
  int credential;
}

/// Where the native side's reports arrive.
final class _Answers implements MapRequestFlutterApi {
  const _Answers(this._answered);

  final void Function(List<MapAnswerMessage> answers) _answered;

  @override
  Future<void> answered(List<MapAnswerMessage> answers) async =>
      _answered(answers);
}

/// [call] with the failure of a channel no native side answers, as under
/// `flutter test`, dropped: nothing is hooked there.
Future<void> _guarded(Future<void> call) async {
  try {
    await call;
  } on PlatformException {
    // No native side answers: nothing is hooked.
  }
}

/// [pattern]'s source as the platform's regular expressions read it, its
/// flags written as the inline ones Java's and ICU's share.
String _platformPattern(RegExp pattern) => [
  if (!pattern.isCaseSensitive) '(?i)',
  if (pattern.isMultiLine) '(?m)',
  if (pattern.isDotAll) '(?s)',
  pattern.pattern,
].join();
