import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('expected a number, found $json'),
};

void main() {
  conformance('geo.longitude.wrap', (c) {
    final input = c.inputMap;
    final answer = switch (input['operation']) {
      'wrap' => wrapLongitude(_number(input['longitude'])),
      'pastRange' => wrapLongitudePastRange(_number(input['longitude'])),
      'delta' => longitudeDelta(_number(input['from']), _number(input['to'])),
      final operation => fail('`$operation` is no operation on a longitude'),
    };
    expectAgrees(answer, c.expect, tolerance: c.fixture.tolerance);
  });
}
