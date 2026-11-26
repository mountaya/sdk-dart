import 'dart:async';

import 'package:meta/meta.dart';

import '../../abort/contracts/abort_signal.dart';
import '../../errors/contracts/mountaya_exception.dart';
import 'page_walk.dart';

/// One page as a walk reads it: its rows, the cursor of the page after it, and what its answer
/// said of itself, which the refusal of a cursor sent twice carries.
typedef CursorPage<R> = ({
  List<R> rows,
  String? nextCursor,
  int status,
  String? requestId,
});

/// A walk of a listing paged by cursor, reading one row at a time and requesting a page only once
/// the rows before it were handed on (`transport.pagination.walk`): the walk the transport's own
/// and `PageWalk` both run.
///
/// The first request carries [cursor], the caller's own, so a walk resumes where an earlier one
/// stopped, and each one after it the `next_cursor` the latest page named. A page may hold fewer
/// rows than it was asked for, or none, and is followed by its cursor all the same: only a null
/// `next_cursor` ends a listing. The walk also stops at [maxPages] requests, which raises nothing,
/// and at a cursor it has already sent, which it refuses to follow: it hands on that page's rows
/// and then raises the base `ApiException`.
///
/// The stream is a single-subscription stream built on a `StreamController`: a cancelled
/// subscription aborts the signal each page is requested under and requests no further page, and
/// an aborted [signal] ends the stream with its reason. However the walk ends, it lets [signal] go.
@internal
final class CursorWalk<R> {
  /// A walk over the pages [page] requests, each under a signal the walk aborts once its
  /// subscription is cancelled or [signal] aborts.
  CursorWalk({
    required this.page,
    this.cursor,
    this.pageSize = PageWalk.defaultPageSize,
    this.maxPages,
    this.signal,
  });

  /// Requests one page from a cursor, `null` for the first page, of a size, under a signal.
  final Future<CursorPage<R>> Function(
    String? cursor,
    int limit,
    AbortSignal signal,
  )
  page;

  /// The cursor the first request carries, or `null` for the listing's first page.
  final String? cursor;

  /// How many rows each request asks for, from 1 to [PageWalk.maxPageSize].
  final int pageSize;

  /// The most requests the walk makes, at least 1, or `null` for no ceiling.
  final int? maxPages;

  /// The caller's signal, which ends the walk with its reason once it aborts.
  final AbortSignal? signal;

  /// Returns the walk's rows, which it starts requesting as the stream is listened to.
  Stream<R> open() {
    final cancelled = AbortSignal();
    Completer<void>? resumed;
    final controller = StreamController<R>(sync: true);
    controller
      ..onListen = () {
        unawaited(
          _run(controller, cancelled, () {
            final waiting = Completer<void>();
            resumed = waiting;
            return waiting.future;
          }),
        );
      }
      ..onResume = () {
        final waiting = resumed;
        resumed = null;
        if (waiting != null && !waiting.isCompleted) waiting.complete();
      }
      ..onCancel = () {
        cancelled.abort();
        final waiting = resumed;
        resumed = null;
        if (waiting != null && !waiting.isCompleted) waiting.complete();
      };
    return controller.stream;
  }

  Future<void> _run(
    StreamController<R> controller,
    AbortSignal cancelled,
    Future<void> Function() untilResumed,
  ) async {
    void fail(Object error, [StackTrace? stack]) {
      if (cancelled.isAborted) return;
      controller
        ..addError(error, stack)
        ..close().ignore();
    }

    if (pageSize < 1 || pageSize > PageWalk.maxPageSize) {
      fail(
        ConfigurationException(
          'A page holds from 1 to ${PageWalk.maxPageSize} rows, and $pageSize is asked for.',
        ),
      );
      return;
    }
    final ceiling = maxPages;
    if (ceiling != null && ceiling < 1) {
      fail(
        ConfigurationException(
          'A walk makes at least one request, and a ceiling of $ceiling allows none.',
        ),
      );
      return;
    }
    final caller = signal;
    final combined = caller == null
        ? null
        : combineAbortSignals([cancelled, caller]);
    final pageSignal = combined?.signal ?? cancelled;
    try {
      var next = cursor;
      final sent = <String>{};
      var requested = 0;
      while (ceiling == null || requested < ceiling) {
        if (cancelled.isAborted) return;
        if (caller != null && caller.isAborted) {
          fail(caller.reason ?? StateError('aborted'));
          return;
        }
        final CursorPage<R> read;
        try {
          read = await page(next, pageSize, pageSignal);
        } on Object catch (error, stack) {
          fail(error, stack);
          return;
        }
        if (next case final from?) sent.add(from);
        requested += 1;
        for (final row in read.rows) {
          while (controller.isPaused && !cancelled.isAborted) {
            await untilResumed();
          }
          if (cancelled.isAborted) return;
          controller.add(row);
        }
        final after = read.nextCursor;
        if (after == null) break;
        if (sent.contains(after)) {
          fail(ApiException(read.status, requestId: read.requestId));
          return;
        }
        next = after;
      }
      if (!cancelled.isAborted) controller.close().ignore();
    } finally {
      // However the walk ends, it lets the caller's signal go, which may outlive it by far.
      combined?.release();
    }
  }
}
