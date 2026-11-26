/// A Data API field selection, written the way the contract writes one: each field a key, `true`
/// selecting a field whole and a map naming the fields beneath an object, in any order
/// (`transport.data.selection`).
///
/// ```dart
/// final select = <String, Object?>{'routes': {'distance': true, 'duration': true}};
/// ```
///
/// One type serves an operation's generated tree, which holds every field in the SDL's order, and
/// a caller's narrowing of it, which is validated against that tree before any request.
typedef FieldSelection = Map<String, Object?>;
