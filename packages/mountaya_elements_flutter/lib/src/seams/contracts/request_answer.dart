import 'package:meta/meta.dart';

/// An answer MapLibre's request hook heard to a request the renderer made for
/// itself: the address MapLibre asked for, whatever redirect the request
/// followed, the HTTP status its answer carried, or `null` where the request
/// reached no answer, whether the request left under headers the map whose
/// rules gave them, this map's or another's, no longer gives, and the credit
/// of a TileJSON the answer held.
///
/// The hook hears an answer of 400 or more, a request that reached none where
/// the platform hears one, a request a rule blocked among them, an answer of
/// 200 to 299, or 304, to an address the renderer asked it to report, and an
/// answer holding a TileJSON's credit; what each means is the renderer's to
/// read. Two are equal where they hold the same.
@immutable
final class RequestAnswer {
  /// The answer to the request to [url], carrying [status], the request sent
  /// under headers its signer no longer gives where [isSuperseded] holds, and
  /// holding a TileJSON crediting [attribution] where it is not `null`.
  const RequestAnswer(
    this.url,
    this.status, {
    this.isSuperseded = false,
    this.attribution,
  });

  /// The address MapLibre asked for, whatever redirect the request followed.
  final String url;

  /// The answer's HTTP status, or `null` where none came.
  final int? status;

  /// Whether the request left under headers the map whose rules gave them no
  /// longer gives: the number of the client's headers it left under is not the
  /// one that map's rules give now, or gave last where it let go of the hook
  /// since.
  ///
  /// It holds for every map that hears the answer, whichever map signed the
  /// request, and never where the hook knows no signer of it.
  final bool isSuperseded;

  /// The credit a TileJSON the answer held states, an answer of 200 to 299
  /// whose body is a TileJSON stating a non-empty `attribution`, or `null`.
  final String? attribution;

  /// Whether the request failed: it reached no answer, or one of 400 or more.
  bool get isFailure => switch (status) {
    null => true,
    final status => status >= 400,
  };

  @override
  bool operator ==(Object other) =>
      other is RequestAnswer &&
      other.url == url &&
      other.status == status &&
      other.isSuperseded == isSuperseded &&
      other.attribution == attribution;

  @override
  int get hashCode => Object.hash(url, status, isSuperseded, attribution);

  @override
  String toString() => [
    'RequestAnswer($url, $status',
    if (isSuperseded) ', superseded',
    if (attribution case final credit?) ', attribution: $credit',
    ')',
  ].join();
}
