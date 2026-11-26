import 'dart:async';

import '../../abort/contracts/abort_signal.dart';
import '../../generated/rest/list_metadata.dart';
import '../../transport/contracts/operation_caller.dart';
import '../../transport/contracts/response.dart';
import 'cursor_walk.dart';

/// A walk of a listing paged by cursor, reading one row at a time and requesting a page only once
/// the rows before it were handed on (`transport.pagination.walk`).
///
/// ```dart
/// final itineraries = PageWalk(
///   query: const rest_schema.GetItinerariesQuery(),
///   page: (query, signal) => client.studio.itineraries.getItineraries(
///     query: query,
///     options: RequestOptions(signal: signal),
///   ),
/// );
/// await for (final itinerary in itineraries) show(itinerary);
/// ```
///
/// Each request is [page] handed [query] with its `limit` replaced by the page size and its
/// `cursor` by the one the walk has reached: on the first request [query]'s own, so a walk resumes
/// where an earlier one stopped, and after it the `next_cursor` the latest page named. A page may
/// hold fewer rows than it was asked for, or none, and is followed by its cursor all the same: only
/// a null `next_cursor` ends a listing. The walk also stops at the ceiling on requests the caller
/// states, which raises nothing, and at a cursor it has already sent, which it refuses to follow:
/// it hands on that page's rows and then raises the base `ApiException`, since following it would
/// read the listing again without end. A page size outside 1 to 100 or a ceiling under one request
/// ends the stream with `ConfigurationException` before any request.
///
/// A paged operation's printed `walk` method, `walkGetItineraries` beside `getItineraries`, is the
/// walk of that one listing; this one walks any listing a function pages through.
///
/// It is a single-subscription stream: listening starts the walk, a cancelled subscription aborts
/// the signal [page] was handed and requests no further page.
final class PageWalk<Q extends PagedQuery<Q>, R> extends Stream<R> {
  /// How many rows a page is asked for where the caller names none.
  static const int defaultPageSize = 50;

  /// The most rows the API puts on a page.
  static const int maxPageSize = 100;

  /// A walk over the listing [page] requests, from [query], asking for [pageSize] rows a page and
  /// making at most [maxPages] requests, or no fewer than the listing holds where it is `null`.
  PageWalk({
    required this.query,
    required this.page,
    this.pageSize = defaultPageSize,
    this.maxPages,
  });

  /// The caller's own query, its filters and `sort` sent on every request, its `cursor` the one
  /// the walk starts from.
  final Q query;

  /// Requests one page: the printed page method, handed the query the walk wrote and the signal
  /// the walk aborts once its subscription is cancelled.
  final Future<Response<List<R>, ListMetadata>> Function(
    Q query,
    AbortSignal signal,
  )
  page;

  /// How many rows each request asks for, from 1 to 100.
  final int pageSize;

  /// The most requests the walk makes, at least 1, or `null` for no ceiling.
  final int? maxPages;

  bool _listened = false;

  @override
  StreamSubscription<R> listen(
    void Function(R event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    if (_listened) throw StateError('Stream has already been listened to.');
    _listened = true;
    final query = this.query;
    final page = this.page;
    return CursorWalk<R>(
      cursor: query.cursor,
      pageSize: pageSize,
      maxPages: maxPages,
      page: (cursor, limit, signal) async {
        final response = await page(
          query.withPage(cursor: cursor, limit: limit),
          signal,
        );
        return (
          rows: response.data,
          nextCursor: response.metadata.pagination.next_cursor,
          status: response.status,
          requestId: response.requestId,
        );
      },
    ).open().listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}
