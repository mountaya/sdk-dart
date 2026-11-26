/// What asking for a fix of the device's position would do, where that can be known without
/// asking; each value's name is its spelling.
enum GeolocationPermission {
  /// A fix that would be refused: the reader refused it, the platform restricts it, or the reader
  /// allows only an approximate one.
  denied,

  /// A fix that would be answered.
  granted,

  /// A permission never asked for, which the app asks the reader for in its own flow.
  prompt,

  /// A platform that does not say.
  unknown,
}
