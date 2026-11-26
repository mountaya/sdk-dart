import 'dart:async';

import 'package:meta/meta.dart';

/// A probe that records every line `cumulativeMeters` measures while a test
/// holds it, so a budget test reads what a burst of work costs in measurements
/// (`route-measure` in the contract's `sdk/hot-paths.yaml`): a measurement is a
/// haversine per vertex of the whole line, and a navigation that measured its
/// route on every fix would pay for its whole length again on the path every
/// fix takes.
///
/// No measurement is recorded anywhere until a test runs its work [inside] a
/// probe, which records the work of that zone alone, so two tests running at
/// once record apart. Without one, a measurement reads one zone value, `null`,
/// and allocates nothing. It is the Dart form of `sdk-swift`'s and
/// `sdk-kotlin`'s `MeasureProbe`, and no library publishes it.
@internal
final class MeasureProbe {
  final List<List<List<double>>> _lines = [];

  /// Every line measured while the probe was held, in the order each was
  /// measured, each the very list `cumulativeMeters` was handed.
  List<List<List<double>>> get lines => List.unmodifiable(_lines);

  /// Runs [work] with the probe held, in a zone of its own: every line
  /// measured by [work], and by what it schedules, is recorded.
  R inside<R>(R Function() work) => runZoned(work, zoneValues: {_held: this});

  /// Records a measurement of [line] in the probe the running zone holds,
  /// and in none where it holds none.
  static void record(List<List<double>> line) {
    if (Zone.current[_held] case final MeasureProbe probe) {
      probe._lines.add(line);
    }
  }

  @override
  String toString() => 'MeasureProbe(lines: ${_lines.length})';
}

/// The key a zone holds its probe under.
const Symbol _held = #mountayaMeasureProbe;
