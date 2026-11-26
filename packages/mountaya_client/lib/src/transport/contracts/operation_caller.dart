import 'dart:typed_data';

import '../../events/contracts/event_stream.dart';
import 'binary_response.dart';
import 'operation_declaration.dart';
import 'request_options.dart';
import 'response.dart';

/// The seam between the printed surface and the transport: every printed method calls one of
/// these, and the transport implements them (SPEC.md sections 3 and 4).
///
/// The printed code encodes what it was handed (path parameters to strings, the query and the
/// body to their wire JSON through their own `toJson`) and hands the transport a decoder for what
/// the operation answers; the transport applies every rule of `sdk/SPEC.md` sections 1 to 6, 12
/// and 13 and decides nothing the declaration does not state.
///
/// Members may be added; none is changed in place, since the printer and the transport are
/// written against the same file.
abstract interface class OperationCaller {
  /// Calls an operation whose success is the JSON envelope, and answers its `data` and
  /// `extensions.metadata` decoded by [decodeData] and [decodeMetadata].
  Future<Response<D, M>> call<D, M>(
    OperationDeclaration operation, {
    required D Function(Object? json) decodeData,
    required M Function(Object? json) decodeMetadata,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    RequestBody? body,
    String? idempotencyKey,
    String? ifMatch,
    RequestOptions? options,
  });

  /// Calls an operation whose success is bytes.
  Future<BinaryResponse> binary(
    OperationDeclaration operation, {
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    RequestBody? body,
    String? idempotencyKey,
    String? ifMatch,
    RequestOptions? options,
  });

  /// Opens an operation whose success is an event stream, each record's `data` decoded by
  /// [decodeEvent], and applies `sdk/SPEC.md` section 12 to it.
  EventStream<E> events<E>(
    OperationDeclaration operation, {
    required E Function(Object? json) decodeEvent,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    RequestOptions? options,
  });

  /// Walks a listing paged by cursor, each row of a page's `data` decoded by [decodeRow], and
  /// requests a page only once the rows before it were handed on (`transport.pagination.walk`).
  ///
  /// Every request carries [query] with its `limit` replaced by [pageSize] and its `cursor` by the
  /// one the walk has reached, starting from [query]'s own, and [headers], the caller's own;
  /// [maxPages] is the most requests the walk makes, or `null` for none.
  Stream<R> walk<R>(
    OperationDeclaration operation, {
    required R Function(Object? json) decodeRow,
    required int pageSize,
    Map<String, String> pathParameters = const {},
    Map<String, Object?>? query,
    Map<String, String> headers = const {},
    int? maxPages,
    RequestOptions? options,
  });

  /// Calls a Data API operation with [input], the selection narrowing its document where one is
  /// given, and answers its result decoded by [decodeResult].
  ///
  /// [select] is a `FieldSelection` in the contract's form (`{'routes': {'distance': true}}`),
  /// validated against the operation's `selection`, its printed tree, before any request.
  Future<R> data<R>(
    DataOperation operation, {
    required Object? input,
    required R Function(Object? json) decodeResult,
    Map<String, Object?>? select,
    RequestOptions? options,
  });
}

/// A request body, in one of the media types an operation takes.
sealed class RequestBody {
  const RequestBody();
}

/// A JSON body: the wire JSON a printed type's `toJson` wrote.
final class JsonBody extends RequestBody {
  /// A body of [json].
  const JsonBody(this.json);

  /// The value the body encodes.
  final Object? json;
}

/// A `multipart/form-data` body, one part per property of the form.
final class MultipartBody extends RequestBody {
  /// A body of [fields] and [files].
  const MultipartBody({this.fields = const {}, this.files = const {}});

  /// The text parts, by name.
  final Map<String, String> fields;

  /// The file parts, by name.
  final Map<String, MultipartFile> files;
}

/// One file part of a [MultipartBody].
final class MultipartFile {
  /// A part of [bytes], named [filename], of [contentType].
  const MultipartFile({required this.bytes, this.filename, this.contentType});

  /// The part's bytes.
  final Uint8List bytes;

  /// The file name the part carries, where one is given.
  final String? filename;

  /// The part's media type, where one is given; a part given none is sent as
  /// `application/octet-stream`.
  final String? contentType;
}

/// The query of a listing paged by an opaque cursor: every operation `sdk/model.json` marks with
/// `pagination` takes one, and the walk reads the listing through it (SPEC.md section 4).
///
/// The walk replaces its `cursor` and `limit` on every request and sends the rest of it as the
/// caller wrote it, filters and `sort` included, since a cursor is bound to the filters and the
/// order it was issued under. The printed query of each such operation implements it.
abstract interface class PagedQuery<Q extends PagedQuery<Q>> {
  /// The position the listing is read from, or `null` for its first page.
  String? get cursor;

  /// How many rows a page holds at most, or `null` for the server's default.
  int? get limit;

  /// This query with its `cursor` and `limit` replaced, every other parameter as it is.
  Q withPage({required String? cursor, required int limit});
}
