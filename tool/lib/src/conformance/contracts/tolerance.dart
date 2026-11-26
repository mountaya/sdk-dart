/// The three kinds of tolerance `sdk/SPEC.md` section 10 defines.
enum ToleranceKind {
  /// `abs(actual - expected) <= value`.
  absolute,

  /// `abs(actual - expected) <= value * abs(expected)`.
  relative,

  /// The difference taken the short way round a circle of 360 degrees.
  angular,
}

/// How close a number must come to the fixture's to agree with it.
final class Tolerance {
  /// A tolerance of [kind] and [value].
  const Tolerance(this.kind, this.value);

  /// The kind, which decides how the difference is measured.
  final ToleranceKind kind;

  /// The bound the difference is held to.
  final double value;

  /// The tolerance a fixture states, or `null` where it states none.
  ///
  /// Throws a [FormatException] for a kind the harness does not know, which fails the fixture.
  static Tolerance? read(Object? json) {
    if (json == null) return null;
    final map = json as Map<String, Object?>;
    final kind = switch (map['kind']) {
      'absolute' => ToleranceKind.absolute,
      'relative' => ToleranceKind.relative,
      'angular' => ToleranceKind.angular,
      final other => throw FormatException('unknown tolerance kind: $other'),
    };
    return Tolerance(kind, (map['value'] as num).toDouble());
  }

  /// Whether [actual] agrees with [expected] under this tolerance.
  ///
  /// A number that is not finite agrees with itself alone.
  bool admits(num actual, num expected) {
    final a = actual.toDouble();
    final e = expected.toDouble();
    if (!a.isFinite || !e.isFinite) return a.isNaN ? e.isNaN : a == e;
    switch (kind) {
      case ToleranceKind.absolute:
        return (a - e).abs() <= value;
      case ToleranceKind.relative:
        return (a - e).abs() <= value * e.abs();
      case ToleranceKind.angular:
        final d = (a - e).abs() % 360;
        return (d < 360 - d ? d : 360 - d) <= value;
    }
  }

  @override
  String toString() => 'Tolerance(${kind.name}, $value)';
}
