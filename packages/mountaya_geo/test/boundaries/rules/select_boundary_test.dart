import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// The box of the boundary [boxes] hold the [center] of, each box an API
/// boundary's own bbox.
List<double>? _selected(List<List<double>> boxes, List<double> center) =>
    selectBoundary([
      for (final (index, box) in boxes.indexed)
        rest_schema.Boundaries(bbox: box, name: 'boundary $index'),
    ], center)?.bbox;

/// `geo.boundaries.select` reads well-formed boxes; these hold the edges
/// `CONTRACT-GAPS.md` answers past its cases.
///
/// A malformed box stands first and a box that holds the center second, so the
/// answer says whether the first held it.
void main() {
  const alps = [5.0, 44.0, 8.0, 47.0];
  const center = [6.88, 45.85];

  test('a box that is not four numbers holds nothing', () {
    for (final box in [
      const [5.0, 44.0, 8.0],
      const [5.0, 44.0, 8.0, 47.0, 0.0],
      const <double>[],
      const [double.nan, 44.0, 8.0, 47.0],
      const [5.0, 44.0, 8.0, double.nan],
    ]) {
      expect(_selected([box, alps], center), same(alps), reason: '$box');
    }
  });

  test('a box drawn backwards holds nothing', () {
    const backwards = [8.0, 44.0, 5.0, 47.0];
    expect(_selected([backwards, alps], center), same(alps));
    // Nor the meridians east of its west edge round to its east one: none of
    // the two holds these, so the first answers.
    expect(_selected([alps, backwards], const [9.0, 45.85]), same(alps));
    expect(_selected([alps, backwards], const [100.0, 45.85]), same(alps));
  });

  test('a box drawn upside down holds nothing', () {
    const upsideDown = [5.0, 47.0, 8.0, 44.0];
    expect(_selected([upsideDown, alps], center), same(alps));
  });

  test('a center short of a coordinate is held by no box', () {
    const hawaii = [-161.0, 18.0, -154.0, 23.0];
    expect(_selected([hawaii, alps], const [6.88]), same(hawaii));
    expect(_selected([hawaii, alps], const []), same(hawaii));
  });
}
