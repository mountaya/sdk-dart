import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';

/// How one request of a search reaches the Data API: the app's call that
/// answers a search input with a search result, its client's `data.search` in
/// one line, or a call through a transport of its own.
///
/// It is the seam that keeps one search: the engine holds the whole of a round
/// above it, the typing pause, the request per branch, the abandon of a round
/// a later one replaced, the fall back from the visible area and the rows,
/// whoever makes the request. [signal] aborts where the engine abandons the
/// request, so a fetch that hands it to its call, through `RequestOptions`,
/// withdraws that call then; its answer is dropped whatever it is. What its
/// future fails with is the failure of the request's branch.
///
/// ```dart
/// final SearchFetch fetch = (input, signal) => mountaya.data.search(
///   input: input,
///   options: RequestOptions(signal: signal),
/// );
/// ```
typedef SearchFetch =
    Future<data_schema.SearchResult> Function(
      data_schema.SearchInput input,
      AbortSignal signal,
    );
