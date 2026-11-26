import 'package:meta/meta.dart';

import '../../credentials/contracts/credential.dart';
import '../../retry/contracts/retry_policy.dart';
import 'base_urls.dart';
import 'response_report.dart';

/// What a client is built with and every call of its transport reads.
@immutable
final class TransportConfiguration {
  /// A configuration of every part a call reads.
  const TransportConfiguration({
    required this.credential,
    required this.language,
    required this.baseUrls,
    required this.retry,
    required this.timeout,
    required this.onResponse,
    required this.decodeOffIsolateAbove,
  });

  /// The credential every request is authenticated with.
  final Credential credential;

  /// The language every request carries as `Accept-Language`, or `null` for `*`.
  final String? language;

  /// The origin of each surface.
  final BaseUrls baseUrls;

  /// The retry policy a call takes where it names none, its wait budget among it.
  final RetryPolicy retry;

  /// The client's budget for each attempt, its `timeout`.
  final Duration timeout;

  /// Called with the report of every attempt an answer came back to.
  final void Function(ResponseReport report)? onResponse;

  /// The size in bytes above which a body is decoded off the calling isolate.
  final int decodeOffIsolateAbove;
}
