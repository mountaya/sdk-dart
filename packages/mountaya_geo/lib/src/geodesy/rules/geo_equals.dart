/// Whether two Geo values are the same, as the contract compares a route
/// (`geo.camera.route-content`): structurally, lists item by item and maps key by key, `NaN` the
/// same as `NaN`, and 0 another than -0.
///
/// Dart's own `==` compares a `List` by identity, holds `NaN` unequal to itself and `0.0` equal to
/// `-0.0`, so every Geo value that is compared reads this instead (SPEC.md section 8).
///
/// A value is the same as itself before anything in it is read, so a map that diffs an unchanged
/// collection against itself compares no element: an identical `NaN` reads equal, as it does
/// item by item, and `0.0` and `-0.0` are never identical.
///
/// It is package-scoped, with [geoHash]: no library a consumer imports exports either, as neither
/// native SDK publishes its value equality, and the Flutter packages reach both through this file
/// alone, with the `implementation_imports` exemption that says so (SPEC.md section 7).
bool geoEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is double && b is double) {
    if (a.isNaN || b.isNaN) return a.isNaN && b.isNaN;
    return a == b && a.isNegative == b.isNegative;
  }
  if (a is num && b is num) return geoEquals(a.toDouble(), b.toDouble());
  if (a is List<Object?> && b is List<Object?>) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!geoEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map<Object?, Object?> && b is Map<Object?, Object?>) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key) || !geoEquals(entry.value, b[entry.key])) {
        return false;
      }
    }
    return true;
  }
  return a == b;
}

/// The hash of a Geo value that agrees with [geoEquals].
int geoHash(Object? value) {
  if (value is double) {
    if (value.isNaN) return 0x7ff8;
    return Object.hash(value, value.isNegative);
  }
  if (value is num) return geoHash(value.toDouble());
  if (value is List<Object?>) return Object.hashAll(value.map(geoHash));
  if (value is Map<Object?, Object?>) {
    return Object.hashAllUnordered([
      for (final entry in value.entries)
        Object.hash(entry.key, geoHash(entry.value)),
    ]);
  }
  return value.hashCode;
}
