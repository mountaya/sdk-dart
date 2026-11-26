import 'package:mountaya_geo/src/search/rules/is_combining_mark.dart';
import 'package:test/test.dart';

void main() {
  test('a mark of every kind is a combining mark', () {
    expect(isCombiningMark(0x0300), isTrue, reason: 'the first accent');
    expect(isCombiningMark(0x0301), isTrue, reason: 'combining acute');
    expect(isCombiningMark(0x093f), isTrue, reason: 'Devanagari vowel sign i');
    expect(isCombiningMark(0x064e), isTrue, reason: 'Arabic fatha');
    expect(isCombiningMark(0x20dd), isTrue, reason: 'enclosing circle');
    expect(isCombiningMark(0x1d165), isTrue, reason: 'beyond the basic plane');
  });

  test('a letter, a digit, a joiner and an emoji are no combining mark', () {
    expect(isCombiningMark(0x65), isFalse);
    expect(isCombiningMark(0x31), isFalse);
    expect(isCombiningMark(0x0915), isFalse, reason: 'Devanagari ka');
    expect(isCombiningMark(0x200d), isFalse, reason: 'zero width joiner');
    expect(isCombiningMark(0x1f600), isFalse, reason: 'an emoji');
    expect(isCombiningMark(-1), isFalse);
    expect(isCombiningMark(0x110000), isFalse);
  });
}
