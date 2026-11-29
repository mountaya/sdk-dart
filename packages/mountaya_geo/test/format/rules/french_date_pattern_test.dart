import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:mountaya_geo/src/format/rules/french_date_pattern.dart';
import 'package:test/test.dart';

/// The no-break space French sets inside a date.
const String _nbsp = '\u00a0';

void main() {
  group('frenchDatePattern', () {
    test('sets every space as a no-break one and the first as `1er`', () {
      expect(
        frenchDatePattern('d MMM y', firstOfMonth: true),
        "'1er'${_nbsp}MMM${_nbsp}y",
      );
      expect(
        frenchDatePattern('EEEE d MMMM y', firstOfMonth: true),
        "EEEE$_nbsp'1er'${_nbsp}MMMM${_nbsp}y",
      );
    });

    test('writes any other day as its field, its spaces still no-break', () {
      expect(
        frenchDatePattern('d MMMM y', firstOfMonth: false),
        'd${_nbsp}MMMM${_nbsp}y',
      );
    });

    test('leaves a day written in two digits as it stands', () {
      expect(frenchDatePattern('dd/MM/y', firstOfMonth: true), 'dd/MM/y');
      expect(
        frenchDatePattern('dd/MM/y HH:mm', firstOfMonth: true),
        'dd/MM/y${_nbsp}HH:mm',
      );
    });

    test('writes no ordinal beside a month in digits, one beside a word', () {
      // Belgian French writes its short date `d/MM/yy`, its first of January
      // `1/01/27`.
      expect(frenchDatePattern('d/MM/yy', firstOfMonth: true), 'd/MM/yy');
      expect(
        frenchDatePattern('d/MM/yy HH:mm', firstOfMonth: true),
        'd/MM/yy${_nbsp}HH:mm',
      );
      expect(frenchDatePattern('d/M', firstOfMonth: true), 'd/M');
      expect(
        frenchDatePattern('d MMM', firstOfMonth: true),
        "'1er'${_nbsp}MMM",
      );
      expect(
        frenchDatePattern('d MMMMM', firstOfMonth: true),
        "'1er'${_nbsp}MMMMM",
      );
    });

    test('writes no ordinal for a day with no month', () {
      expect(frenchDatePattern('EEE d', firstOfMonth: true), 'EEE${_nbsp}d');
      expect(
        frenchDatePattern('d LLL', firstOfMonth: true),
        "'1er'${_nbsp}LLL",
      );
    });

    test(
      'sets the spaces of quoted text and keeps its ASCII letters quoted',
      () {
        expect(
          frenchDatePattern("HH 'h' mm 'min' ss 's'", firstOfMonth: false),
          "HH$_nbsp'h'${_nbsp}mm$_nbsp'min'${_nbsp}ss$_nbsp's'",
        );
        // A letter outside ASCII is no field, so it needs no quotes.
        expect(
          frenchDatePattern("EEEE d MMMM y 'à' HH:mm", firstOfMonth: true),
          "EEEE$_nbsp'1er'${_nbsp}MMMM${_nbsp}y$_nbspà${_nbsp}HH:mm",
        );
        expect(
          frenchDatePattern("d MMM y' à 'HH:mm", firstOfMonth: false),
          'd${_nbsp}MMM${_nbsp}y$_nbspà${_nbsp}HH:mm',
        );
      },
    );

    test('reads two apostrophes as one, inside and outside quoted text', () {
      expect(
        frenchDatePattern("d MMM ''yy", firstOfMonth: true),
        "'1er'${_nbsp}MMM$_nbsp''''yy",
      );
      expect(
        frenchDatePattern("'l''an' y", firstOfMonth: false),
        "'l''an'${_nbsp}y",
      );
    });

    test('sets a thin and a narrow no-break space as no-break ones too', () {
      expect(
        frenchDatePattern('d\u2009MMM\u202fy', firstOfMonth: false),
        'd${_nbsp}MMM${_nbsp}y',
      );
    });

    test('writes what a French formatter reads as French typography', () async {
      await initializeDateFormatting('fr');
      final first = DateTime.utc(2027, 1, 1);
      String written(String pattern, DateTime instant) => DateFormat(
        frenchDatePattern(pattern, firstOfMonth: instant.day == 1),
        'fr',
      ).format(instant);

      expect(
        written('EEEE d MMMM y', first),
        'vendredi${_nbsp}1er${_nbsp}janvier${_nbsp}2027',
      );
      expect(
        written('d MMM y', DateTime.utc(2026, 3, 14)),
        '14${_nbsp}mars${_nbsp}2026',
      );
      expect(written('dd/MM/y', first), '01/01/2027');
      expect(
        written("HH 'h' mm", DateTime.utc(2027, 1, 1, 9, 26)),
        '09${_nbsp}h${_nbsp}26',
      );
      expect(written("d MMM ''yy", first), "1er${_nbsp}janv.$_nbsp'27");
    });
  });
}
