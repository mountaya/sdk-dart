import 'package:mountaya_client/src/dates/rules/format_timestamp.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

/// `transport.dates.reviver`: the case's answer read as a printed type reads it, answered with
/// whether the value at `key` became an instant, and which one, written back as a request writes
/// it.
///
/// What a value becomes is decided by the type its property is declared as, never by its key or
/// its look: a field the contract declares a date-time is read through `wire.dateTime`, the one
/// reader every such printed property reads through; any other string field is read as a
/// `String`; and an object the contract leaves open is read as `wire.openMap`, inside which a
/// string stays a string. The answer carries the field at `key` and, where the case names
/// `within`, the open object holding the same field, which is where the value is read.
///
/// A declared value the anchor refuses is no instant and fails the decode of the answer holding
/// it, which a printed type raises as a `FormatException` the transport answers with the base
/// `ApiException`; `decodes` says whether the answer decoded at all, true for a null and for a
/// value an open object holds, and is answered where the case states it.
void main() {
  conformance('transport.dates.reviver', (c) {
    final input = c.inputMap;
    final key = input['key'] as String;
    final value = input['value'];
    final within = input['within'] as String?;
    final answer = <String, Object?>{
      key: value,
      ?within: {key: value},
    };
    DateTime? instant;
    var decodes = true;
    if (within != null) {
      final open = wire.field(answer, within, wire.openMap);
      expect(
        open[key],
        value,
        reason: 'nothing inside an open object is coerced',
      );
    } else if (input['declared'] == true) {
      try {
        instant = wire.fieldOrNull(answer, key, wire.dateTime);
      } on FormatException {
        decodes = false;
      }
    } else {
      expect(wire.fieldOrNull(answer, key, wire.string), value);
    }
    expectAgrees({
      'instant': instant != null,
      'iso': instant == null ? null : formatTimestamp(instant),
      if (c.expectMap.containsKey('decodes')) 'decodes': decodes,
    }, c.expect);
  });
}
