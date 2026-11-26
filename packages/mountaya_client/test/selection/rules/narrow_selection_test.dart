import 'package:mountaya_client/src/selection/rules/narrow_selection.dart';
import 'package:mountaya_client/src/selection/rules/query_document.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

const FieldSelection _tree = {
  'routes': {
    'analysis': {'elevations': true},
    'distance': true,
  },
  'duration': true,
};

void main() {
  test('an object selected with true is selected with its whole subtree', () {
    final whole = narrowSelection(_tree, const {'routes': true});
    expect(whole, {'routes': _tree['routes']});
    expect(
      queryDocument('directions', 'DirectionsInput!', whole),
      queryDocument('directions', 'DirectionsInput!', const {
        'routes': {
          'analysis': {'elevations': true},
          'distance': true,
        },
      }),
    );
    expect(
      narrowSelection(_tree, const {
        'routes': {'analysis': true},
      }),
      {
        'routes': {
          'analysis': {'elevations': true},
        },
      },
    );
  });

  test(
    'an object selected with anything but true or its fields is refused',
    () {
      expect(
        () => narrowSelection(_tree, const {'routes': false}),
        throwsA(
          isA<SelectionException>().having((e) => e.path, 'path', ['routes']),
        ),
      );
    },
  );

  test('a value given fields beneath it is refused', () {
    expect(
      () => narrowSelection(_tree, const {
        'duration': {'x': true},
      }),
      throwsA(isA<SelectionException>()),
    );
  });

  test('a selection that names nothing is refused, at any depth', () {
    expect(
      () => narrowSelection(_tree, const {}),
      throwsA(isA<SelectionException>()),
    );
    expect(
      () => narrowSelection(_tree, const {'routes': <String, Object?>{}}),
      throwsA(isA<SelectionException>()),
    );
  });

  test('two orders of the same fields print one document', () {
    final one = narrowSelection(_tree, const {
      'duration': true,
      'routes': {'distance': true},
    });
    final other = narrowSelection(_tree, const {
      'routes': {'distance': true},
      'duration': true,
    });
    expect(
      queryDocument('directions', 'DirectionsInput!', one),
      queryDocument('directions', 'DirectionsInput!', other),
    );
  });
}
