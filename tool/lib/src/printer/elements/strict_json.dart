import 'elements_table_exception.dart';

/// The JSON document [text] holds, read strictly: an object's members in the
/// order the document writes them, a key written twice refused, and anything
/// that is not JSON refused, each refusal naming [file].
///
/// An object is a `Map<String, Object?>`, an array a `List<Object?>`, a number
/// an `int` where it is written with no fraction and no exponent and a `double`
/// otherwise. `dart:convert` keeps the last of two members of one name, so the
/// printer reads its tables here.
Object? decodeStrictJson(String text, String file) {
  final reader = _JsonReader(text, file);
  final value = reader.value('');
  reader.end();
  return value;
}

final class _JsonReader {
  _JsonReader(this.text, this.file);

  final String text;
  final String file;
  int at = 0;

  Never refuse(String what) =>
      throw ElementsTableException('$file is not JSON: $what at offset $at');

  void space() {
    while (at < text.length) {
      final unit = text.codeUnitAt(at);
      if (unit != 0x20 && unit != 0x09 && unit != 0x0a && unit != 0x0d) return;
      at += 1;
    }
  }

  void end() {
    space();
    if (at != text.length) refuse('text after the document');
  }

  Object? value(String path) {
    space();
    if (at >= text.length) refuse('the document ends early');
    final unit = text.codeUnitAt(at);
    if (unit == 0x7b) return object(path);
    if (unit == 0x5b) return array(path);
    if (unit == 0x22) return string();
    if (text.startsWith('true', at)) {
      at += 4;
      return true;
    }
    if (text.startsWith('false', at)) {
      at += 5;
      return false;
    }
    if (text.startsWith('null', at)) {
      at += 4;
      return null;
    }
    return number();
  }

  Map<String, Object?> object(String path) {
    at += 1;
    final members = <String, Object?>{};
    space();
    if (at < text.length && text.codeUnitAt(at) == 0x7d) {
      at += 1;
      return members;
    }
    while (true) {
      space();
      if (at >= text.length || text.codeUnitAt(at) != 0x22) {
        refuse('a member with no name');
      }
      final key = string();
      final place = path.isEmpty ? key : '$path.$key';
      if (members.containsKey(key)) {
        throw ElementsTableException('$file `$path` writes `$key` twice');
      }
      space();
      if (at >= text.length || text.codeUnitAt(at) != 0x3a) refuse('no `:`');
      at += 1;
      members[key] = value(place);
      space();
      if (at >= text.length) refuse('an object never closed');
      final unit = text.codeUnitAt(at);
      at += 1;
      if (unit == 0x7d) return members;
      if (unit != 0x2c) refuse('no `,` between members');
    }
  }

  List<Object?> array(String path) {
    at += 1;
    final items = <Object?>[];
    space();
    if (at < text.length && text.codeUnitAt(at) == 0x5d) {
      at += 1;
      return items;
    }
    while (true) {
      items.add(value('$path[${items.length}]'));
      space();
      if (at >= text.length) refuse('an array never closed');
      final unit = text.codeUnitAt(at);
      at += 1;
      if (unit == 0x5d) return items;
      if (unit != 0x2c) refuse('no `,` between items');
    }
  }

  String string() {
    at += 1;
    final out = StringBuffer();
    var run = at;
    while (true) {
      if (at >= text.length) refuse('a string never closed');
      final unit = text.codeUnitAt(at);
      if (unit == 0x22) {
        out.write(text.substring(run, at));
        at += 1;
        return out.toString();
      }
      if (unit < 0x20) refuse('a control character in a string');
      if (unit != 0x5c) {
        at += 1;
        continue;
      }
      out.write(text.substring(run, at));
      at += 1;
      if (at >= text.length) refuse('an escape never ended');
      final escape = text.codeUnitAt(at);
      at += 1;
      switch (escape) {
        case 0x22 || 0x5c || 0x2f:
          out.writeCharCode(escape);
        case 0x62:
          out.writeCharCode(0x08);
        case 0x66:
          out.writeCharCode(0x0c);
        case 0x6e:
          out.writeCharCode(0x0a);
        case 0x72:
          out.writeCharCode(0x0d);
        case 0x74:
          out.writeCharCode(0x09);
        case 0x75:
          if (at + 4 > text.length) refuse('a `\\u` escape never ended');
          final code = int.tryParse(text.substring(at, at + 4), radix: 16);
          if (code == null) refuse('a `\\u` escape of no four hex digits');
          out.writeCharCode(code);
          at += 4;
        default:
          refuse('an escape JSON does not name');
      }
      run = at;
    }
  }

  num number() {
    final match = _number.matchAsPrefix(text, at);
    if (match == null) refuse('no value');
    final written = match[0] ?? '';
    at = match.end;
    final whole = !written.contains(RegExp('[.eE]'));
    return whole ? int.parse(written) : double.parse(written);
  }
}

final RegExp _number = RegExp(
  r'-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?',
);
