import 'session_snapshot.dart';

/// A source of session tokens read by a snapshot and telling its listeners of each change: the
/// shape `SessionTokenEngine` has, and the one a source of the application's own takes.
///
/// The [snapshot] is a synchronous read, since the transport reads it on every request and a map
/// sets its headers from it on every change, and neither can await. A request made while the
/// source holds no token and reports a mint on its way waits for the next snapshot that holds one
/// or reports none on its way (`transport.session.first-token`).
abstract interface class SessionTokenSource {
  /// The source's state now: the token, its expiry, the user it names, whether a mint is on its
  /// way, and the last mint's failure.
  SessionSnapshot get snapshot;

  /// Every snapshot that replaces the one before it, as a broadcast stream, so every listener is
  /// told of every change.
  ///
  /// `SessionTokenEngine`'s also tells a listener the snapshot it listened at, first, and hands one
  /// that falls behind only the newest, as both native SDKs tell a subscriber; the transport reads
  /// a source's stream either way.
  Stream<SessionSnapshot> subscribe();
}
