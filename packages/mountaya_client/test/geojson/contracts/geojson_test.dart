import 'dart:collection';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

/// A list that counts every read of its length or of an item, so a test sees what a comparison
/// reads of it.
final class _CountingList<E> extends ListBase<E> {
  _CountingList(this._items);

  final List<E> _items;

  /// How many times the length or an item was read.
  int reads = 0;

  @override
  int get length {
    reads += 1;
    return _items.length;
  }

  @override
  set length(int value) => throw UnsupportedError('The list is fixed.');

  @override
  E operator [](int index) {
    reads += 1;
    return _items[index];
  }

  @override
  void operator []=(int index, E value) =>
      throw UnsupportedError('The list is fixed.');
}

/// Whether [a] equals [b], read through `==` as a map's diff reads it.
bool _equal(Object a, Object b) => a == b;

void main() {
  // A map diffs the value it drew before against the one it is handed, on every redraw, and an
  // unchanged value is the same object: compared with itself, or with a geometry sharing its
  // positions, a geometry reads none of them, however many it holds.
  group('a large geometry compared with itself', () {
    final positions = _CountingList<List<double>>([
      for (var i = 0; i < 100000; i++) [6.4 + i / 1e6, 45.06, 1200.0 + i % 500],
    ]);
    final rings = _CountingList<List<List<double>>>([positions]);
    final polygons = _CountingList<List<List<List<double>>>>([rings]);
    final position = _CountingList<double>([6.4, 45.06, 1200]);

    setUp(() {
      for (final list in [positions, rings, polygons, position]) {
        list.reads = 0;
      }
    });

    void expectNothingRead() {
      expect(
        [positions.reads, rings.reads, polygons.reads, position.reads],
        [0, 0, 0, 0],
      );
    }

    test('reads none of its positions, of whichever type', () {
      final line = GeoJsonLineString(positions);
      for (final geometry in <GeoJsonGeometry>[
        GeoJsonPoint(position),
        GeoJsonMultiPoint(positions),
        line,
        GeoJsonMultiLineString(rings),
        GeoJsonPolygon(rings),
        GeoJsonMultiPolygon(polygons),
        GeoJsonGeometryCollection([line, GeoJsonPolygon(rings)]),
      ]) {
        expect(_equal(geometry, geometry), isTrue, reason: geometry.type);
      }
      expectNothingRead();
    });

    test('reads none of the positions another geometry shares with it', () {
      expect(
        _equal(GeoJsonLineString(positions), GeoJsonLineString(positions)),
        isTrue,
      );
      expect(_equal(GeoJsonPolygon(rings), GeoJsonPolygon(rings)), isTrue);
      final line = GeoJsonLineString(positions);
      expect(
        _equal(
          GeoJsonGeometryCollection([line]),
          GeoJsonGeometryCollection([line]),
        ),
        isTrue,
      );
      expectNothingRead();
    });
  });

  test('a geometry equals another of equal positions alone', () {
    const line = GeoJsonLineString([
      [6.4, 45.06],
      [6.41, 45.07, 1200],
    ]);
    expect(
      _equal(
        line,
        const GeoJsonLineString([
          [6.4, 45.06],
          [6.41, 45.07, 1200],
        ]),
      ),
      isTrue,
    );
    expect(
      _equal(
        line,
        const GeoJsonLineString([
          [6.4, 45.06],
          [6.41, 45.07],
        ]),
      ),
      isFalse,
    );
    expect(
      _equal(
        line,
        const GeoJsonMultiPoint([
          [6.4, 45.06],
          [6.41, 45.07, 1200],
        ]),
      ),
      isFalse,
    );
    expect(
      _equal(
        const GeoJsonGeometryCollection([line]),
        const GeoJsonGeometryCollection([
          GeoJsonLineString([
            [6.4, 45.06],
            [6.41, 45.07, 1200],
          ]),
        ]),
      ),
      isTrue,
    );
  });

  // `==` is reflexive: a geometry holding a position that is not a number is still itself.
  test('a geometry holding NaN equals itself', () {
    final point = GeoJsonPoint([double.nan, 45.06]);
    expect(_equal(point, point), isTrue);
  });
}
