import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// Whether a points-of-interest picker notes the overlay draws nothing at the
/// camera's [zoom], over an overlay whose floor is [minZoom]: while the zoom is
/// not at least the note zoom, as the picker reads `poiPanelNoteZoom`.
bool _notes(double zoom, double? minZoom) =>
    !(zoom >= poiPanelNoteZoom(minZoom));

/// `geo.layers.poi-rows` states the note below the floor, never at it, and never
/// for a floor that is no number; these hold a camera zoom that is no number,
/// which `CONTRACT-GAPS.md` answers as the native SDKs do: it notes.
void main() {
  test('a camera zoom that is no number is not at least the floor, so it '
      'notes', () {
    expect(poiPanelNoteZoom(12), 12);
    expect(_notes(double.nan, 12), isTrue);
  });

  test('the note stands below the floor, never at it', () {
    expect(_notes(11.9, 12), isTrue);
    expect(_notes(12, 12), isFalse);
  });

  test('a floor left out or that is no number is no zoom at all, so no zoom '
      'that is a number notes', () {
    expect(poiPanelNoteZoom(null), double.negativeInfinity);
    expect(poiPanelNoteZoom(double.nan), double.negativeInfinity);
    expect(_notes(3, null), isFalse);
    expect(_notes(3, double.nan), isFalse);
  });
}
