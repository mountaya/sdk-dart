import 'dart:math' as math;

import '../contracts/profile_span.dart';

/// [stretches] in distance order with no overlap, the one reading the
/// gradient a curve is painted with and every lookup of a distance share.
///
/// Each is read in order, one of no length left out, and where two would
/// share ground the earlier keeps it, the later starting where the earlier
/// ends. A stretch keeps its own members through it, so a classified stretch
/// keeps its word and a table's row its own. Stretches that start at one
/// distance keep the order they are given in.
List<S> curveSpans<S extends ProfileSpan<S>>(List<S> stretches) {
  final ordered = <(int, S)>[];
  for (var index = 0; index < stretches.length; index++) {
    final stretch = stretches[index];
    final from = math.min(stretch.from, stretch.to);
    final to = math.max(stretch.from, stretch.to);
    if (to > from) ordered.add((index, stretch.spanning(from, to)));
  }
  // A stable sort: two that start at one distance keep the order they are
  // given in.
  ordered.sort((a, b) {
    if (a.$2.from == b.$2.from) return a.$1.compareTo(b.$1);
    return a.$2.from < b.$2.from ? -1 : 1;
  });
  final resolved = <S>[];
  var cursor = double.negativeInfinity;
  for (final (_, span) in ordered) {
    final from = math.max(span.from, cursor);
    if (span.to <= from) continue;
    resolved.add(span.spanning(from, span.to));
    cursor = span.to;
  }
  return resolved;
}
