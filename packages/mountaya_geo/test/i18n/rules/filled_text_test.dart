import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.i18n.counted-words` fills templates of one placeholder; these hold which
/// placeholder a template fills, as `CONTRACT-GAPS.md` answers it: the first
/// `{name}`, a name of ASCII letters and digits led by a letter.
void main() {
  test('a template holding two placeholders fills the first alone', () {
    expect(filledText('{elapsed} of {total}', '15 min'), '15 min of {total}');
  });

  test(
    'a placeholder is a name of ASCII letters and digits led by a letter',
    () {
      expect(
        filledText('{1st} {é} {} {a_b} {stop2} {last}', 'x'),
        '{1st} {é} {} {a_b} x {last}',
      );
    },
  );

  test('a brace that opens no placeholder is passed over', () {
    expect(filledText('{{value}}', 'x'), '{x}');
  });

  test('a template holding no placeholder is written as it is', () {
    expect(filledText('Open {', 'x'), 'Open {');
  });

  test('values by name are written exactly as handed, in every placeholder '
      'of their name', () {
    expect(
      filledTextByName(r'{max} {min} {max} {other}', {
        'min': r'$&',
        'max': r'\1',
      }),
      r'\1 $& \1 {other}',
    );
    expect(filledTextByName('no placeholder', {'min': '1'}), 'no placeholder');
    expect(filledTextByName('{1x} {x1}', {'x1': 'a', '1x': 'b'}), '{1x} a');
  });
}
