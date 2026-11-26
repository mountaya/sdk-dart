import 'dart:convert';

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

const String _name = '["coalesce", ["get", "name:fr"], ["get", "name"]]';

Object? _json(String text) => jsonDecode(text);

Object? _relabel(String textField) =>
    relabelTextField(_json(textField), rest_schema.Language.fr);

void main() {
  test("a read of a name field reads the language's name, falling back to the "
      'default', () {
    expect(_relabel('["get", "name"]'), _json(_name));
    expect(_relabel('["get", "name:latin"]'), _json(_name));
    expect(_relabel('["get", "name_en"]'), _json(_name));
    expect(_relabel('"{name}"'), _json(_name));
    expect(
      _relabel('["coalesce", ["get", "name:en"], ["get", "name"]]'),
      _json(_name),
    );
    expect(
      relabelTextField('{name}', rest_schema.Language.ja),
      _json('["coalesce", ["get", "name:ja"], ["get", "name"]]'),
    );
  });

  test('the rest of the label stays', () {
    expect(
      _relabel(r'"{name}\n{ele} m"'),
      _json('["concat", $_name, "\\n", ["get", "ele"], " m"]'),
    );
    expect(
      _relabel('["step", ["zoom"], "", 10, ["get", "name"]]'),
      _json('["step", ["zoom"], "", 10, $_name]'),
    );
    expect(
      _relabel(
        '["format", ["get", "name"], {"font-scale": 1.2}, "\\n", {}, '
        '["get", "ref"], {"font-scale": 0.8}]',
      ),
      _json(
        '["format", $_name, {"font-scale": 1.2}, "\\n", {}, ["get", "ref"], '
        '{"font-scale": 0.8}]',
      ),
    );
    // A match's input and labels decide, and stay; each output says the name,
    // and an output standing where the label does is the name alone rather
    // than a row of one.
    expect(
      _relabel(
        '["match", ["get", "class"], "peak", ["concat", ["get", "name"]], '
        '["get", "ref"]]',
      ),
      _json('["match", ["get", "class"], "peak", $_name, ["get", "ref"]]'),
    );
    expect(
      _relabel('["upcase", ["get", "name"]]'),
      _json('["upcase", $_name]'),
    );
  });

  test('names joined by white space read as one name', () {
    expect(_relabel(r'"{name:latin}\n{name:nonlatin}"'), _json(_name));
    expect(
      _relabel(
        '["concat", ["get", "name:latin"], " ", ["get", "name:nonlatin"]]',
      ),
      _json(_name),
    );
    // A row of names and white space keeps the first name's options in a
    // format.
    expect(
      _relabel(
        '["format", ["get", "name:latin"], {"font-scale": 1.2}, "\\n", '
        '["get", "name:nonlatin"]]',
      ),
      _json('["format", $_name, {"font-scale": 1.2}]'),
    );
  });

  test('a row that is the name alone under an operand is a concat of one', () {
    expect(
      _relabel(
        '["upcase", ["concat", ["get", "name:latin"], "\\n", '
        '["get", "name:nonlatin"]]]',
      ),
      _json('["upcase", ["concat", $_name]]'),
    );
    expect(
      _relabel('["concat", "\\n", ["get", "name"], " "]'),
      _json('["concat", "\\n", $_name, " "]'),
    );
  });

  test('a label that reads no name, or that already reads the language, is '
      'left alone', () {
    expect(_relabel('["get", "ref"]'), isNull);
    expect(_relabel('["get", "place_name"]'), isNull);
    expect(_relabel('"{ref}"'), isNull);
    expect(_relabel('"Summit"'), isNull);
    expect(_relabel('12'), isNull);
    expect(_relabel(_name), isNull);
    expect(relabelTextField(null, rest_schema.Language.fr), isNull);
  });

  test('a name the walk cannot rewrite without saying it twice or dropping '
      'text is left alone', () {
    expect(_relabel('"{name} ({name:en})"'), isNull);
    expect(_relabel('"{name} {ref} {name:en}"'), isNull);
    expect(_relabel('["slice", ["get", "name"], 0, 3]'), isNull);
    expect(_relabel('["let", "n", ["get", "name"], ["var", "n"]]'), isNull);
    // A separator written as a literal is text, and a name on each side of it
    // is twice.
    expect(
      _relabel(
        '["concat", ["get", "name"], ["literal", " / "], ["get", "name:en"]]',
      ),
      isNull,
    );
  });

  test('a legacy function is the name alone only where every stop is', () {
    expect(
      _relabel('{"stops": [[8, "{name}"], [12, "{name:latin}"]]}'),
      _json(_name),
    );
    expect(_relabel('{"stops": [[8, "{name}"], [12, "{ref}"]]}'), isNull);
    expect(_relabel('{"base": 1}'), isNull);
  });

  // `CONTRACT-GAPS.md` lists `case` outputs among the edges no case states,
  // answered as the first SDK's walk answers them.
  test("each output of a case says the name, its conditions as written", () {
    expect(
      _relabel(
        '["case", ["has", "name"], ["get", "name"], '
        '["==", ["get", "class"], "peak"], ["get", "ele"], "{name}"]',
      ),
      _json(
        '["case", ["has", "name"], $_name, '
        '["==", ["get", "class"], "peak"], ["get", "ele"], "{name}"]',
      ),
    );
    expect(
      _relabel('["case", ["has", "ref"], ["get", "ref"], ["get", "name"]]'),
      _json('["case", ["has", "ref"], ["get", "ref"], $_name]'),
    );
  });

  test("a let's result is walked and its bindings stay", () {
    expect(
      _relabel('["let", "size", 2, ["get", "name"]]'),
      _json('["let", "size", 2, $_name]'),
    );
  });

  test('a label nested past the limit is left alone, with no recursion', () {
    String nested(int depth) =>
        '${'["upcase", ' * (depth - 1)}["get", "name"]${']' * (depth - 1)}';
    expect(
      _relabel(nested(maxLabelDepth)),
      _json(nested(maxLabelDepth).replaceFirst('["get", "name"]', _name)),
    );
    expect(_relabel(nested(maxLabelDepth + 1)), isNull);
    Object? deep = ['get', 'name'];
    for (var index = 0; index < 10000; index++) {
      deep = ['upcase', deep];
    }
    expect(relabelTextField(deep, rest_schema.Language.fr), isNull);
  });

  // `CONTRACT-GAPS.md`: two spellings of one text under canonical equivalence
  // are two texts, so a label reading the other spelling of the language does
  // not read the language yet.
  test('a label reading a canonically equivalent spelling of the language is '
      'relabelled', () {
    const precomposed = ['get', 'name:caf\u00e9'];
    const decomposed = ['get', 'name:cafe\u0301'];
    expect(
      relabelTextField([
        'coalesce',
        precomposed,
        ['get', 'name'],
      ], const rest_schema.Language('caf\u00e9')),
      isNull,
    );
    expect(
      relabelTextField([
        'coalesce',
        precomposed,
        ['get', 'name'],
      ], const rest_schema.Language('cafe\u0301')),
      [
        'coalesce',
        decomposed,
        ['get', 'name'],
      ],
    );
  });
}
