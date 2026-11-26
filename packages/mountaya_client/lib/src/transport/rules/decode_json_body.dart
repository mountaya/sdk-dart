import 'dart:convert';
import 'dart:isolate';

import 'package:meta/meta.dart';

import '../contracts/transport_answer.dart';

/// The size above which a body is decoded off the calling isolate where the client names no other:
/// the value `Mountaya`'s signature states, which no library a consumer imports publishes by this
/// name.
@internal
const int defaultDecodeOffIsolateAbove = 256 * 1024;

/// Returns [answer]'s body read as JSON and built into its type by [build] (SPEC.md section 4).
///
/// Every body is decoded by `utf8.decoder.fuse(json.decoder)`, which skips the intermediate string,
/// and a body larger than [offIsolateAbove] is decoded and built by `Isolate.run`, so a large
/// GeoJSON answer costs no frame on the isolate a screen draws on. Such a body goes there as a
/// `TransferableTypedData` built from the chunks the network handed over, which is its one copy:
/// it is never joined here, and the transfer itself copies nothing. A failure there is the
/// decode's failure, which the future completes with.
Future<T> decodeJsonBody<T>(
  TransportAnswer answer,
  T Function(Object? json) build, {
  required int offIsolateAbove,
}) {
  if (answer.length > offIsolateAbove) {
    return _decodeElsewhere(
      TransferableTypedData.fromList(answer.chunks),
      build,
    );
  }
  final bytes = answer.body;
  return Future.sync(() => build(readJson(bytes)));
}

/// Returns [body] decoded and built by [build] in an isolate of its own, whose value returns by
/// `Isolate.exit`, without a copy.
///
/// It is a function of its own so that the closure sent there captures the transferable and
/// [build] alone: a closure carries every variable its scope captures, and one written beside a
/// closure over the chunks would send them too, copying the body after all.
Future<T> _decodeElsewhere<T>(
  TransferableTypedData body,
  T Function(Object? json) build,
) => Isolate.run(() => build(readJson(body.materialize().asUint8List())));

/// Returns [bytes] read as JSON, throwing a `FormatException` where they are none.
Object? readJson(List<int> bytes) =>
    utf8.decoder.fuse(json.decoder).convert(bytes);
