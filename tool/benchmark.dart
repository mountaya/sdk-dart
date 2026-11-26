/// The microbenchmarks of SPEC.md section 7, run as `dart run tool/benchmark.dart`: what a hot path
/// costs in time, beside the budget tests that hold what it costs in work.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:args/args.dart';
import 'package:clock/clock.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const _usage = '''
Times what a hot path costs, on the VM it runs on: `dart run` for the JIT, or a binary
`dart compile exe` builds for the ahead-of-time code an app ships, written under the ignored
`build/` so no binary lands beside the source. Each figure is the median of the rounds, after a
round that warms the code up. It asserts nothing: a budget test holds the work a path does, and
this says what that work takes.

  dart run tool/benchmark.dart [--only fix|decode]... [--rounds <n>]
  dart compile exe -o build/benchmark tool/benchmark.dart && build/benchmark [--only ...]

fix     one position read along a followed route of 6,000 vertices, about 30 km: through
        RouteFollowingEngine.setPosition, which reads every stretch of the route at each fix,
        and through navigationProgressAt, which reads those ahead of the progress
decode   a JSON body of GeoJSON lines decoded as the client decodes one on the calling isolate,
        utf8.decoder.fuse(json.decoder), at sizes about the 256 KiB above which the client
        decodes off it, beside what the calling isolate and the whole decode take off it''';

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addMultiOption('only', allowed: ['fix', 'decode'])
    ..addOption('rounds', defaultsTo: '7')
    ..addFlag('help', abbr: 'h', negatable: false);
  final ArgResults options;
  try {
    options = parser.parse(arguments);
  } on FormatException catch (error) {
    stderr.writeln('${error.message}\n\n$_usage');
    exitCode = 64;
    return;
  }
  final rounds = int.tryParse(options.option('rounds') ?? '');
  if (options.flag('help') || rounds == null || rounds < 1) {
    stdout.writeln(_usage);
    if (rounds == null || rounds < 1) exitCode = 64;
    return;
  }
  final only = options.multiOption('only');
  if (only.isEmpty || only.contains('fix')) await _fix(rounds);
  if (only.isEmpty || only.contains('decode')) await _decode(rounds);
}

/// The median of [values].
double _median(List<double> values) {
  final sorted = [...values]..sort();
  return sorted[sorted.length ~/ 2];
}

/// The microseconds [work] takes per call, the median of [rounds] rounds of [calls] calls, after
/// one round that warms it up.
double _perCall(int rounds, int calls, void Function(int call) work) {
  final perCall = <double>[];
  for (var round = 0; round <= rounds; round += 1) {
    final watch = clock.stopwatch()..start();
    for (var call = 0; call < calls; call += 1) {
      work(call);
    }
    watch.stop();
    if (round > 0) perCall.add(watch.elapsedMicroseconds / calls);
  }
  return _median(perCall);
}

/// The meters of one degree of latitude on the mean sphere.
const double _metersPerDegree = 111195.0797;

/// A route of [vertices] vertices about 5 m apart, bending gently north and south as it goes east
/// from the equator, and the position [meters] along it moved 5 m north of it.
({List<List<double>> line, List<double> Function(double meters) beside}) _route(
  int vertices,
) {
  const step = 5 / _metersPerDegree;
  final line = [
    for (var vertex = 0; vertex < vertices; vertex += 1)
      [vertex * step, math.sin(vertex / 400) * 0.002],
  ];
  return (
    line: line,
    beside: (meters) {
      final at = math.min(meters / 5, vertices - 1.0);
      return [at * step, math.sin(at / 400) * 0.002 + 5 / _metersPerDegree];
    },
  );
}

Future<void> _fix(int rounds) async {
  const vertices = 6000;
  const fixes = 2000;
  final (:line, :beside) = _route(vertices);
  final route = NavigationRoute(line: line, duration: 7200);
  final length = routeLengthMeters(line);

  // The engine, following the route: each fix is a position a little farther along it.
  final engine = RouteFollowingEngine<String>(
    route: (request, signal) async => route,
  )..start('the far end');
  await Future<void>.delayed(Duration.zero);
  final followed = engine.state.route;
  if (followed == null) {
    stderr.writeln('the engine followed no route');
    exitCode = 1;
    return;
  }
  final positions = [
    for (var fix = 0; fix < fixes; fix += 1) beside(fix * length / fixes / 4),
  ];
  // Each fix reads every stretch of the route, behind the progress and ahead of it alike, so a
  // round that starts again behind the progress the last one left costs what the first did.
  final throughEngine = _perCall(
    rounds,
    fixes,
    (fix) => engine.setPosition(positions[fix]),
  );
  engine.close();

  var previous = 0.0;
  final throughProgress = _perCall(rounds, fixes, (fix) {
    if (fix == 0) previous = 0;
    previous = navigationProgressAt(
      followed,
      positions[fix],
      previous: previous,
    ).along;
  });

  stdout
    ..writeln(
      'fix: a route of $vertices vertices, ${(length / 1000).toStringAsFixed(1)} km, '
      '$fixes fixes over its first quarter, median of $rounds rounds',
    )
    ..writeln(
      '  RouteFollowingEngine.setPosition  ${throughEngine.toStringAsFixed(1)} µs a fix',
    )
    ..writeln(
      '  navigationProgressAt              ${throughProgress.toStringAsFixed(1)} µs a fix',
    );
}

/// A JSON body of about [bytes] bytes, a feature collection of GeoJSON lines with properties, as a
/// directions answer or an itinerary's segments carry them.
Uint8List _body(int bytes) {
  final random = math.Random(7);
  final features = <Object?>[];
  var size = 0;
  while (size < bytes) {
    final coordinates = [
      for (var vertex = 0; vertex < 50; vertex += 1)
        [
          6.86 + random.nextDouble() / 100,
          45.92 + random.nextDouble() / 100,
          1000 + random.nextInt(3000),
        ],
    ];
    final feature = {
      'type': 'Feature',
      'id': 'segment_${features.length}',
      'properties': {
        'name': 'Segment ${features.length}',
        'distance': random.nextDouble() * 1000,
        'duration': random.nextInt(3600),
        'surface': 'gravel',
      },
      'geometry': {'type': 'LineString', 'coordinates': coordinates},
    };
    features.add(feature);
    size += utf8.encode(jsonEncode(feature)).length + 1;
  }
  return utf8.encode(
    jsonEncode({
      'data': {'type': 'FeatureCollection', 'features': features},
    }),
  );
}

/// [bytes] read as the client reads a body: UTF-8 into JSON in one pass, no string between.
Object? _readJson(List<int> bytes) =>
    utf8.decoder.fuse(json.decoder).convert(bytes);

Future<void> _decode(int rounds) async {
  stdout.writeln(
    'decode: GeoJSON bodies, median of $rounds rounds; off the isolate, the calling isolate\'s '
    'share is what it spends handing the body over',
  );
  for (final kib in [16, 32, 64, 128, 192, 256, 384, 512, 1024]) {
    final body = _body(kib * 1024);
    // Chunks of 64 KiB, as a socket hands a body over.
    final chunks = [
      for (var start = 0; start < body.length; start += 65536)
        Uint8List.sublistView(
          body,
          start,
          math.min(body.length, start + 65536),
        ),
    ];
    final calls = math.max(3, 4096 ~/ kib);
    final here = _perCall(rounds, calls, (_) => _readJson(body));

    final handing = <double>[];
    final whole = <double>[];
    for (var round = 0; round <= rounds; round += 1) {
      final watch = clock.stopwatch()..start();
      final transferable = TransferableTypedData.fromList(chunks);
      final decoded = Isolate.run(
        () => _readJson(transferable.materialize().asUint8List()),
      );
      final handed = watch.elapsedMicroseconds;
      await decoded;
      if (round > 0) {
        handing.add(handed.toDouble());
        whole.add(watch.elapsedMicroseconds.toDouble());
      }
    }
    stdout.writeln(
      '  ${'${(body.length / 1024).round()} KiB'.padLeft(9)}  on the isolate '
      '${(here / 1000).toStringAsFixed(2).padLeft(6)} ms   off it: calling isolate '
      '${(_median(handing) / 1000).toStringAsFixed(2).padLeft(5)} ms, whole '
      '${(_median(whole) / 1000).toStringAsFixed(2).padLeft(6)} ms',
    );
  }
}
