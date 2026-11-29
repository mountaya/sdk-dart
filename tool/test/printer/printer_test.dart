import 'dart:convert';
import 'dart:io';

import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/src/printer/client/dart_file.dart';
import 'package:mountaya_tool/src/printer/client/enum_printer.dart';
import 'package:mountaya_tool/src/printer/client/print_client.dart';
import 'package:mountaya_tool/src/printer/client/printed_files.dart';
import 'package:mountaya_tool/src/printer/generate/printed_tree.dart';
import 'package:mountaya_tool/src/printer/model/model.dart';
import 'package:mountaya_tool/src/printer/model/printer_error.dart';
import 'package:mountaya_tool/src/printer/text/code.dart';
import 'package:mountaya_tool/src/printer/text/dart_text.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The digest a miniature model's files print in their header, which names no checkout.
const String goldenDigest =
    '0000000000000000000000000000000000000000000000000000000000000000';

/// What the printer refuses, never skips, and the text rules it lays every file out by.
void main() {
  final root = ContractCheckout.repositoryRoot();
  final golden = File(
    p.join(root?.path ?? '', 'tool', 'test', 'printer', 'golden', 'model.json'),
  );

  /// The miniature model, decoded, for a test to change before it prints.
  Map<String, Object?> miniature() =>
      jsonDecode(golden.readAsStringSync()) as Map<String, Object?>;

  Map<String, Object?> rest(Map<String, Object?> model) =>
      model['rest'] as Map<String, Object?>;

  List<Object?> schemas(Map<String, Object?> model) =>
      rest(model)['schemas'] as List<Object?>;

  Map<String, Object?> schema(Map<String, Object?> model, String name) =>
      schemas(model)
          .cast<Map<String, Object?>>()
          .firstWhere((schema) => schema['name'] == name);

  Matcher refusal(String fragment) => throwsA(
    isA<PrinterError>().having(
      (error) => error.message,
      'message',
      contains(fragment),
    ),
  );

  group('refuses', () {
    test('a modelVersion it was not written for', () {
      final model = miniature()..['modelVersion'] = 3;
      expect(() => Model.read(model), refusal('modelVersion 3'));
    });

    test('a type of a kind it does not know', () {
      final model = miniature();
      final properties = schema(model, 'Widget')['properties'] as List<Object?>;
      (properties.first as Map<String, Object?>)['type'] = {'kind': 'tuple'};
      expect(() => Model.read(model), refusal('a type of kind `tuple`'));
    });

    test('a component of a kind it does not know', () {
      final model = miniature();
      schemas(model).add({
        'name': 'Odd',
        'kind': 'interface',
        'usage': ['response'],
        'unit': 'core',
      });
      expect(
        () => Model.read(model),
        refusal('a component of kind `interface`'),
      );
    });

    test('a success of a kind it does not know', () {
      final model = miniature();
      final operation =
          (rest(model)['operations'] as List<Object?>).first
              as Map<String, Object?>;
      (operation['success'] as Map<String, Object?>)['kind'] = 'websocket';
      expect(() => Model.read(model), refusal('a success of kind `websocket`'));
    });

    group('a form part\'s encoding', () {
      Map<String, Object?> content(Map<String, Object?> model, String id) {
        final operation = (rest(model)['operations'] as List<Object?>)
            .cast<Map<String, Object?>>()
            .firstWhere((operation) => operation['operationId'] == id);
        final body = operation['requestBody'] as Map<String, Object?>;
        return (body['content'] as List<Object?>).first as Map<String, Object?>;
      }

      Object? printed(Map<String, Object?> model) => printClient(
        Model.read(model),
        packageVersion: '1.2.3',
        modelDigest: goldenDigest,
      );

      test('for a property the form does not hold', () {
        final model = miniature();
        content(model, 'postWidgetImport')['encoding'] = [
          {'property': 'picture', 'contentType': 'image/png'},
        ];
        expect(
          () => printed(model),
          refusal('an encoding for `picture`, which the form does not hold'),
        );
      });

      test('for a text part, which carries no media type', () {
        final model = miniature();
        content(model, 'postWidgetImport')['encoding'] = [
          {'property': 'note', 'contentType': 'text/markdown'},
        ];
        expect(() => printed(model), refusal('`note`, a text part'));
      });

      test('that states what no part is printed with', () {
        final model = miniature();
        content(model, 'postWidgetImport')['encoding'] = [
          {
            'property': 'file',
            'contentType': 'image/png',
            'headers': <String, Object?>{},
          },
        ];
        expect(() => Model.read(model), refusal('states `headers`'));
      });

      test('that names one part twice', () {
        final model = miniature();
        content(model, 'postWidgetImport')['encoding'] = [
          {'property': 'file', 'contentType': 'image/png'},
          {'property': 'file', 'contentType': 'image/jpeg'},
        ];
        expect(() => Model.read(model), refusal('`file` encoded twice'));
      });

      test('on a body that is no form', () {
        final model = miniature();
        content(model, 'putWidgetPicture')['encoding'] = [
          {'property': 'file', 'contentType': 'image/png'},
        ];
        expect(
          () => printed(model),
          refusal('an encoding on a body as `application/json`'),
        );
      });
    });

    group("a surface's error codes", () {
      Object? printed(Map<String, Object?> model) => printClient(
        Model.read(model),
        packageVersion: '1.2.3',
        modelDigest: goldenDigest,
      );

      test('where a REST envelope states none', () {
        final model = miniature();
        final properties =
            schema(model, 'Error')['properties'] as List<Object?>;
        properties.removeWhere(
          (property) =>
              (property as Map<String, Object?>)['name'] == 'extensions',
        );
        expect(
          () => printed(model),
          refusal('rest.schemas.Error: no `extensions.code`'),
        );
      });

      test('where the Data API states no ErrorCode', () {
        final model = miniature();
        final data = model['data'] as Map<String, Object?>;
        (data['enums'] as List<Object?>).removeWhere(
          (enumeration) =>
              (enumeration as Map<String, Object?>)['name'] == 'ErrorCode',
        );
        expect(() => printed(model), refusal('no `ErrorCode`'));
      });

      test('where a code is no string', () {
        final model = miniature();
        final tiles = model['tiles'] as Map<String, Object?>;
        final envelope = (tiles['schemas'] as List<Object?>)
            .cast<Map<String, Object?>>()
            .firstWhere((schema) => schema['name'] == 'Error');
        final extensions = (envelope['properties'] as List<Object?>)
            .cast<Map<String, Object?>>()
            .firstWhere((property) => property['name'] == 'extensions');
        final type = extensions['type'] as Map<String, Object?>;
        final code = (type['properties'] as List<Object?>).first as Map;
        (code['type'] as Map)['enum'] = ['NOT_FOUND', 404];
        expect(() => printed(model), refusal('`404` is no string'));
      });
    });

    test('a package version that is no MAJOR.MINOR.PATCH', () {
      for (final version in const [
        '0.2.0-SNAPSHOT',
        '1.2.0-rc.1',
        '1.2.0+build.7',
        'v0.2.0',
        '01.2.0',
        '1.02.0',
        '1.2',
        '1.2.0.0',
        '1000000000.0.0',
        '1.2.0\n',
        '',
        'latest',
      ]) {
        expect(
          () => printClient(
            Model.read(miniature()),
            packageVersion: version,
            modelDigest: goldenDigest,
          ),
          refusal('no package version'),
          reason: version,
        );
      }
    });

    test(
      'a package version in the form the API reads is printed as written',
      () {
        for (final version in const [
          '0.0.0',
          '0.2.0',
          '1.10.0',
          '999999999.999999999.999999999',
        ]) {
          final printed = printClient(
            Model.read(miniature()),
            packageVersion: version,
            modelDigest: goldenDigest,
          );
          expect(
            printed.values.any(
              (text) => text.contains("packageVersion = '$version';"),
            ),
            isTrue,
            reason: version,
          );
        }
      },
    );

    test('a component name Dart cannot spell', () {
      final model = miniature();
      schema(model, 'WidgetFormat')['name'] = 'Widget-Format';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('no name Dart can spell'),
      );
    });

    test('a property named with a reserved word', () {
      final model = miniature();
      final properties =
          schema(model, 'Pagination')['properties'] as List<Object?>;
      (properties.first as Map<String, Object?>)['name'] = 'class';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('`class` is no name Dart can spell'),
      );
    });

    test('a property that would shadow a prefix the printed code reads', () {
      final model = miniature();
      final properties =
          schema(model, 'Pagination')['properties'] as List<Object?>;
      (properties.first as Map<String, Object?>)['name'] = 'wire';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('a name the printed class uses'),
      );
    });

    test('a synthesized name a component holds', () {
      final model = miniature();
      schemas(model).add({
        'name': 'GetWidgetsQuery',
        'kind': 'object',
        'usage': ['response'],
        'unit': 'core',
        'properties': <Object?>[],
      });
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('`GetWidgetsQuery`'),
      );
    });

    test('a webhook type the envelope\'s enum does not name', () {
      final model = miniature();
      (rest(model)['webhooks'] as List<Object?>).add({
        'type': 'widget.exploded',
        'unit': 'admin',
        'envelope': 'WebhookEvent',
        'object': 'WidgetEventObject',
      });
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('no member for widget.exploded'),
      );
    });

    test('a webhook envelope other than WebhookEvent', () {
      final model = miniature();
      final webhook =
          (rest(model)['webhooks'] as List<Object?>).first
              as Map<String, Object?>;
      webhook['envelope'] = 'Widget';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('delivered in `Widget`'),
      );
    });

    test('a reference to no component', () {
      final model = miniature();
      final properties =
          schema(model, 'Pagination')['properties'] as List<Object?>;
      (properties.first as Map<String, Object?>)['type'] = {
        'kind': 'ref',
        'name': 'Nowhere',
      };
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('`Nowhere` names no component'),
      );
    });

    test('a path parameter the path does not hold', () {
      final model = miniature();
      final operation =
          (rest(model)['operations'] as List<Object?>).first
              as Map<String, Object?>;
      operation['path'] = '/v1/widgets';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('is not in the path'),
      );
    });

    // `CONTRACT-GAPS.md`, array and object parameters: a query parameter is a scalar or a list of
    // scalars, which the transport writes one pair per item, and any other shape stops the
    // printer, as it stops both native printers, rather than reaching the request as the text
    // Dart prints for it.
    for (final (what, type) in <(String, Map<String, Object?>)>[
      (
        'a map of free-form keys',
        {
          'kind': 'map',
          'values': {'kind': 'string'},
        },
      ),
      ('a value of no declared type', {'kind': 'any'}),
      (
        'a list of lists',
        {
          'kind': 'array',
          'items': {
            'kind': 'array',
            'items': {'kind': 'string'},
          },
        },
      ),
      (
        'a list of maps',
        {
          'kind': 'array',
          'items': {
            'kind': 'map',
            'values': {'kind': 'string'},
          },
        },
      ),
    ]) {
      test('$what as a query parameter', () {
        final model = miniature();
        final operation =
            (rest(model)['operations'] as List<Object?>).first
                as Map<String, Object?>;
        (operation['queryParameters'] as List<Object?>).add({
          'name': 'filter',
          'required': false,
          'type': type,
        });
        expect(
          () => printClient(
            Model.read(model),
            packageVersion: '1.2.3',
            modelDigest: goldenDigest,
          ),
          refusal('the query parameter `filter` has no query spelling'),
        );
      });
    }

    test('a listing that pages by cursor and takes no cursor', () {
      final model = miniature();
      final operation =
          (rest(model)['operations'] as List<Object?>).first
              as Map<String, Object?>;
      (operation['queryParameters'] as List<Object?>).removeAt(0);
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('pages by cursor'),
      );
    });

    test('a listing that pages by cursor and answers no list of rows', () {
      final model = miniature();
      final operation =
          (rest(model)['operations'] as List<Object?>).first
              as Map<String, Object?>;
      final success = operation['success'] as Map<String, Object?>;
      success['data'] = {
        'type': {'kind': 'ref', 'name': 'Widget'},
      };
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('answers no list of rows, which no walk reads'),
      );
    });

    test('an operation named as the walk of a listing beside it', () {
      final model = miniature();
      final operations = rest(model)['operations'] as List<Object?>;
      final copy =
          jsonDecode(jsonEncode(operations.first)) as Map<String, Object?>;
      copy['operationId'] = 'walkGetWidgets';
      operations.add(copy);
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('`walkGetWidgets` is no method name'),
      );
    });

    test('a path parameter a walk takes a parameter of its own by', () {
      final model = miniature();
      final operation =
          (rest(model)['operations'] as List<Object?>).first
              as Map<String, Object?>;
      final parameter =
          (operation['pathParameters'] as List<Object?>).first
              as Map<String, Object?>;
      operation['path'] = (operation['path'] as String).replaceFirst(
        '{${parameter['name']}}',
        '{pageSize}',
      );
      parameter['name'] = 'pageSize';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('a path parameter named `pageSize`'),
      );
    });

    test('a field tree naming a field its type does not hold', () {
      final model = miniature();
      final data = model['data'] as Map<String, Object?>;
      final operation =
          (data['operations'] as List<Object?>).first as Map<String, Object?>;
      (operation['selection'] as List<Object?>).add({'name': 'nothing'});
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('holds no `nothing`'),
      );
    });

    List<Object?> members(Map<String, Object?> model, String enumeration) =>
        schema(model, enumeration)['members'] as List<Object?>;

    List<Object?> dataMembers(Map<String, Object?> model) =>
        (((model['data'] as Map<String, Object?>)['enums'] as List<Object?>)
                    .first
                as Map<String, Object?>)['members']
            as List<Object?>;

    test('an enum member name that does not start with its type\'s name', () {
      final model = miniature();
      members(model, 'WidgetFormat').add({'value': 'kml', 'name': 'ExportKml'});
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('`ExportKml` does not start with its type\'s name'),
      );
    });

    for (final name in [
      'WidgetFormat',
      'WidgetFormat_kml',
      'WidgetFormatkml',
    ]) {
      test('an enum member name leaving no words after its type\'s: $name', () {
        final model = miniature();
        members(model, 'WidgetFormat').add({'value': 'kml', 'name': name});
        expect(
          () => printClient(
            Model.read(model),
            packageVersion: '1.2.3',
            modelDigest: goldenDigest,
          ),
          refusal('`$name` leaves'),
        );
      });
    }

    for (final name in ['GEAR__2', '_GEAR', 'GEAR-2']) {
      test('a Data API enum member holding no word: $name', () {
        final model = miniature();
        dataMembers(model).add({'name': name});
        expect(
          () => printClient(
            Model.read(model),
            packageVersion: '1.2.3',
            modelDigest: goldenDigest,
          ),
          refusal('`$name` holds an empty word'),
        );
      });
    }

    test('two enum members printed alike, naming both', () {
      final model = miniature();
      members(
        model,
        'WidgetSize',
      ).add({'value': 1024, 'name': 'WidgetSizeSize512'});
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal(
          '`WidgetSize512` and `WidgetSizeSize512` are both printed as `size512`',
        ),
      );
      final data = miniature();
      dataMembers(data).add({'name': 'Gear'});
      expect(
        () => printClient(
          Model.read(data),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('`GEAR` and `Gear` are both printed as `gear`'),
      );
    });

    for (final (enumeration, name, printed, value) in [
      ('WidgetFormat', 'WidgetFormatValue', 'value', 'value'),
      ('WidgetFormat', 'WidgetFormatFromJson', 'fromJson', 'from-json'),
      ('WidgetFormat', 'WidgetFormatToJson', 'toJson', 'to-json'),
      ('WidgetFormat', 'WidgetFormatValues', 'values', 'values'),
      ('WidgetFormat', 'WidgetFormatLength', 'length', 'length'),
      ('WidgetFormat', 'WidgetFormatHashCode', 'hashCode', 'hash-code'),
      ('WidgetFormat', 'WidgetFormatCore', 'core', 'core'),
      ('WidgetSize', 'WidgetSizeAbs', 'abs', 1),
    ]) {
      test('an enum member printed as $printed, which its type answers', () {
        final model = miniature();
        members(model, enumeration).add({'value': value, 'name': name});
        expect(
          () => printClient(
            Model.read(model),
            packageVersion: '1.2.3',
            modelDigest: goldenDigest,
          ),
          refusal(
            '`$name` is printed as `$printed`, a name the type answers itself',
          ),
        );
      });
    }
  });

  // SPEC.md section 3: the model states the unit of everything the printer splits, and the
  // printer splits by it and by no list of its own, the core printed so it compiles alone.
  group('splits by the unit the model states', () {
    List<Object?> operations(Map<String, Object?> model) =>
        rest(model)['operations'] as List<Object?>;

    Map<String, Object?> operation(Map<String, Object?> model, String id) =>
        operations(model)
            .cast<Map<String, Object?>>()
            .firstWhere((operation) => operation['operationId'] == id);

    Map<String, String> printed(Map<String, Object?> model) => printClient(
      Model.read(model),
      packageVersion: '1.2.3',
      modelDigest: goldenDigest,
    );

    test('refuses a component that names no unit', () {
      final model = miniature();
      schema(model, 'Widget').remove('unit');
      expect(
        () => Model.read(model),
        refusal('rest.schemas[0].unit: expected a string, found nothing'),
      );
    });

    test('refuses a unit it does not know', () {
      final model = miniature();
      operation(model, 'getWidgets')['unit'] = 'ops';
      expect(
        () => Model.read(model),
        refusal('a unit `ops`, which this printer does not know'),
      );
    });

    test('refuses a group whose operations span both units', () {
      final model = miniature();
      operation(model, 'deleteWidget')['unit'] = 'core';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('a group hangs on one unit'),
      );
    });

    test('refuses anything of the Tile API in the admin unit', () {
      final model = miniature();
      ((model['tiles'] as Map<String, Object?>)['operations'] as List<Object?>)
              .cast<Map<String, Object?>>()
              .first['unit'] =
          'admin';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('nothing of the Tile API'),
      );
    });

    test('refuses a core that would name a type of the admin unit', () {
      final model = miniature();
      schema(model, 'Widget')['unit'] = 'admin';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('`Widget`, a type of the admin unit'),
      );
    });

    test('refuses webhook events of two units', () {
      final model = miniature();
      ((rest(model)['webhooks'] as List<Object?>).last
              as Map<String, Object?>)['unit'] =
          'core';
      expect(
        () => printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        ),
        refusal('every event is received in one'),
      );
    });

    test('prints the admin unit into its own package, reading the core from its lib/src/, and the '
        'core with nothing of the unit', () {
      final files = printed(miniature());
      final core = [
        for (final path in files.keys)
          if (path.startsWith('mountaya_client/')) path,
      ];
      final admin = [
        for (final path in files.keys)
          if (path.startsWith('mountaya_admin/')) path,
      ];
      expect(core.length + admin.length, files.length);
      expect(
        admin,
        contains('mountaya_admin/lib/src/generated/accessors/admin.dart'),
      );
      expect(
        admin,
        contains(
          'mountaya_admin/lib/src/generated/webhooks/webhook_event.dart',
        ),
      );
      expect(
        admin,
        contains('mountaya_admin/lib/src/generated/rest/widget_format.dart'),
      );
      expect(
        core,
        isNot(
          contains('mountaya_client/lib/src/generated/accessors/admin.dart'),
        ),
      );
      expect(
        core,
        isNot(
          contains('mountaya_client/lib/src/generated/rest/widget_format.dart'),
        ),
      );
      for (final path in core) {
        expect(files[path], isNot(contains('mountaya_admin')), reason: path);
        expect(
          files[path],
          isNot(contains('implementation_imports')),
          reason: path,
        );
      }
      final accessor =
          files['mountaya_admin/lib/src/generated/accessors/admin_exports.dart'] ??
          '';
      expect(
        accessor,
        contains(
          "import 'package:mountaya_client/src/transport/contracts/operation_caller.dart';",
        ),
      );
      expect(
        accessor,
        contains(
          '// ignore_for_file: implementation_imports, non_constant_identifier_names, '
          'unintended_html_in_doc_comment',
        ),
      );
      expect(files, isNot(contains('mountaya_admin/lib/rest_schema.dart')));
      final adminTypes = files['mountaya_admin/lib/admin_schema.dart'] ?? '';
      expect(
        adminTypes,
        contains(
          "library;\n\nexport 'src/generated/rest/gadget_event_object.dart'",
        ),
      );
      expect(adminTypes, isNot(contains("export 'package:mountaya_client")));
      expect(
        files['mountaya_client/lib/rest_schema.dart'],
        isNot(contains('gadget_event_object')),
      );
      expect(
        files['mountaya_admin/lib/src/generated/webhooks/widget_created_event.dart'],
        contains("import '../../../admin_schema.dart' as admin_schema;"),
      );
      expect(
        files['mountaya_client/lib/src/generated/generated_surface.dart'],
        isNot(contains('admin')),
      );
    });
  });

  group('a printed file', () {
    final header = PrintedFiles('v0.0.0', modelDigest: goldenDigest).headerOf;

    test('of the core refuses to import anything of the admin unit', () {
      final file = DartFile(
        'mountaya_client/lib/src/generated/rest/widget.dart',
        header,
      );
      expect(
        () => file.import(
          'mountaya_admin/lib/src/generated/rest/gadget.dart',
          names: const ['Gadget'],
        ),
        refusal('the core names nothing of the admin unit'),
      );
    });

    test('of the admin unit imports the core by its package, its own by its path, and names the '
        'lint that trips in its header', () {
      final file =
          DartFile('mountaya_admin/lib/src/generated/rest/gadget.dart', header)
            ..import(
              'mountaya_client/lib/src/generated/wire.dart',
              prefix: 'wire',
            )
            ..import(
              'mountaya_admin/lib/src/generated/rest/widget_format.dart',
              names: const ['WidgetFormat'],
            );
      file.writer.line('final WidgetFormat? format = wire.any(null);');
      final text = file.text;
      expect(
        text,
        contains(
          "import 'package:mountaya_client/src/generated/wire.dart' as wire;",
        ),
      );
      expect(text, contains("import 'widget_format.dart';"));
      expect(
        text,
        contains(
          '// ignore_for_file: implementation_imports, non_constant_identifier_names',
        ),
      );
    });
  });

  // sdk/SPEC.md section 12: every member of a stream's union is an ordinary event unless the
  // section names its part, so the reader reads the members the printer prints from the model,
  // a member a later tag adds among them, and none it keeps by hand.
  group('a stream\'s union', () {
    String streams(Map<String, Object?> model) =>
        printClient(
          Model.read(model),
          packageVersion: '1.2.3',
          modelDigest: goldenDigest,
        )['mountaya_client/lib/src/generated/streams.dart'] ??
        fail('the printer printed no `streams.dart`');

    test('is named by each operation that opens a stream of it', () {
      final printed = streams(miniature());
      expect(printed, contains("'getWidgetEvents': WidgetEvent,"));
      expect(printed, contains("import 'rest/widget_event.dart';"));
      expect(printed, contains("WidgetEvent: {'created', 'deleted'},"));
    });

    test('holds every member the model gives it, a later one included', () {
      final model = miniature();
      schemas(model).add({
        'name': 'WidgetMovedEvent',
        'kind': 'object',
        'usage': ['response'],
        'unit': 'core',
        'description': 'A widget was moved.',
        'properties': [
          {
            'name': 'type',
            'required': true,
            'discriminatorValue': 'moved',
            'type': {'kind': 'ref', 'name': 'WidgetEventType'},
            'description': "The frame's kind.",
          },
        ],
      });
      (schema(model, 'WidgetEvent')['members'] as List<Object?>).add({
        'value': 'moved',
        'type': 'WidgetMovedEvent',
      });
      expect(
        streams(model),
        contains("WidgetEvent: {'created', 'deleted', 'moved'},"),
      );
    });
  });

  group('what a printed value writes', () {
    Map<String, String> printed(Map<String, Object?> model) => printClient(
      Model.read(model),
      packageVersion: '1.2.3',
      modelDigest: goldenDigest,
    );

    String file(Map<String, String> files, String path) =>
        files[path] ?? fail('the printer printed no `$path`');

    // `transport.response.envelope`: an answer's web address is kept as the wire sent it, and one
    // a request carries is refused with no scheme as the request's JSON is written.
    test('a web address is its text, and only a request refuses one with no '
        'scheme', () {
      final files = printed(miniature());
      final answer = file(
        files,
        'mountaya_client/lib/src/generated/rest/widget.dart',
      );
      expect(answer, contains('final rfc3986.Url? homepage;'));
      expect(answer, contains("wire.fieldOrNull(map, 'homepage', wire.url)"));
      expect(answer, isNot(contains('writeUrl')));
      final request = file(
        files,
        'mountaya_client/lib/src/generated/rest/widget_picture_params.dart',
      );
      expect(request, contains("'url': wire.writeUrl(url)"));
      expect(
        file(files, 'mountaya_client/lib/src/generated/wire.dart'),
        isNot(contains('core.Uri')),
      );
    });

    // A value the model marks secret, a session token among them, is never printed by the SDK:
    // no printed type writes a value of its own into text, so there is nothing to redact, and the
    // day one does this test names the marks it must honour.
    test('no value is written into text, a secret one included', () {
      final model = miniature();
      final properties = schema(model, 'Widget')['properties'] as List<Object?>;
      for (final property in properties.cast<Map<String, Object?>>()) {
        property['secret'] = true;
      }
      for (final MapEntry(key: path, value: source) in printed(model).entries) {
        expect(
          source,
          isNot(contains(RegExp(r'\bString toString\('))),
          reason:
              '$path prints a value into text, which must redact every '
              'property `sdk/model.json` marks `secret`',
        );
      }
    });
  });

  group('enum members', () {
    String rest(String type, String name) =>
        memberName(memberWords(type, name, MemberNaming.varnames));

    String data(String type, String name) =>
        memberName(memberWords(type, name, MemberNaming.dataApi));

    test('take the words after the type\'s name, in lowerCamelCase', () {
      expect(rest('TileLayerType', 'TileLayerTypeLine'), 'line');
      expect(rest('TileSourceType', 'TileSourceTypeRasterDem'), 'rasterDem');
      expect(rest('Language', 'LanguageFr'), 'fr');
      expect(
        rest('WebhookEventType', 'WebhookEventTypeOrganizationMemberUpdated'),
        'organizationMemberUpdated',
      );
    });

    test('keep the type\'s last word before a first word starting with a '
        'digit', () {
      expect(rest('ElevationTileSize', 'ElevationTileSize512'), 'size512');
      expect(rest('UsageStatusClass', 'UsageStatusClass2xx'), 'class2xx');
      expect(
        rest('WebhookHealthWindow', 'WebhookHealthWindow24h'),
        'window24h',
      );
      expect(
        memberWords(
          'UsageStatusClass',
          'UsageStatusClass2xx',
          MemberNaming.varnames,
        ),
        ['Class', '2xx'],
      );
    });

    test('split a Data API name at each underscore', () {
      expect(data('ActivitySlug', 'HIKING_AND_TRAIL'), 'hikingAndTrail');
      expect(data('SteepnessBand', 'FROM_25_TO_30'), 'from25To30');
      expect(data('POICategory', 'HUT'), 'hut');
    });

    test('name one member alike on REST and the Data API', () {
      expect(
        rest('TrailDifficultyType', 'TrailDifficultyTypeMtb0'),
        data('TrailDifficultyType', 'MTB_0'),
      );
      expect(data('TrailDifficultyType', 'MTB_0'), 'mtb0');
      expect(
        rest('ActivitySlug', 'ActivitySlugHikingAndTrail'),
        data('ActivitySlug', 'HIKING_AND_TRAIL'),
      );
    });

    // sdk/SPEC.md section 9: an inline set the model names with `enumNames` takes the constants
    // `x-enum-varnames` gives it, a leading `-` reading `Descending`; one it names nothing keeps
    // its values unnamed, as before the contract named them.
    group('of an inline set', () {
      Map<String, Object?> sortOf(Map<String, Object?> model) {
        final operations =
            (model['rest'] as Map<String, Object?>)['operations']
                as List<Object?>;
        final listing = operations.cast<Map<String, Object?>>().firstWhere(
          (operation) => operation['operationId'] == 'getWidgets',
        );
        return (listing['queryParameters'] as List<Object?>)
            .cast<Map<String, Object?>>()
            .map((parameter) => parameter['type'] as Map<String, Object?>)
            .firstWhere((type) => type['name'] == 'GetWidgetsSort');
      }

      String sortFile(Map<String, Object?> model) =>
          printClient(
            Model.read(model),
            packageVersion: '1.2.3',
            modelDigest: goldenDigest,
          )['mountaya_client/lib/src/generated/rest/get_widgets_sort.dart'] ??
          fail('the printer printed no `GetWidgetsSort`');

      test('are the names the model gives them, one constant to a value', () {
        final model = miniature();
        sortOf(model)['enumNames'] = [
          'GetWidgetsSortCreatedAtDescending',
          'GetWidgetsSortName',
        ];
        final printed = sortFile(model);
        expect(
          printed,
          contains(
            'static const GetWidgetsSort createdAtDescending = GetWidgetsSort(',
          ),
        );
        expect(printed, contains("    '-created_at',\n  );"));
        expect(
          printed,
          contains(
            "static const GetWidgetsSort name = GetWidgetsSort('name');",
          ),
        );
        expect(printed, contains('/// `-created_at`, as the wire spells it.'));
        expect(
          printed,
          contains(
            'the\n/// constants below are the values the contract names',
          ),
        );
        expect(printed, isNot(contains('which it gives no name')));
      });

      test('are none where the model names none', () {
        final printed = sortFile(miniature());
        expect(printed, isNot(contains('static const')));
        expect(printed, contains('which it gives no name a constant could'));
      });

      test('are refused where the names and the values differ in count', () {
        final model = miniature();
        sortOf(model)['enumNames'] = ['GetWidgetsSortCreatedAtDescending'];
        expect(
          () => Model.read(model),
          refusal('names 1 of 2 values: one name to a value'),
        );
      });
    });

    test('take a trailing underscore where Dart reserves the word', () {
      expect(rest('ManeuverType', 'ManeuverTypeContinue'), 'continue_');
      expect(data('ManeuverType', 'CONTINUE'), 'continue_');
      expect(rest('IdempotentReplayed', 'IdempotentReplayedTrue'), 'true_');
      expect(rest('InvoiceStatus', 'InvoiceStatusVoid'), 'void_');
      expect(rest('WidgetKind', 'WidgetKindGet'), 'get');
    });
  });

  group('DartText', () {
    test('names a file in snake_case after its type', () {
      expect(DartText.snakeCase('GeoJSONLineString'), 'geo_json_line_string');
      expect(DartText.snakeCase('POICategory'), 'poi_category');
      expect(
        DartText.snakeCase('DeleteItinerarySegment409Metadata'),
        'delete_itinerary_segment409_metadata',
      );
      expect(DartText.snakeCase('TileJson'), 'tile_json');
      expect(DartText.snakeCase('OSMTag'), 'osm_tag');
    });

    test('folds a webhook type to UpperCamelCase', () {
      expect(
        DartText.upperCamel('organization.ai_provider_config.updated'),
        'OrganizationAiProviderConfigUpdated',
      );
    });

    test('spells a string literal', () {
      expect(DartText.literal(r"it's $5 \ a"), r"'it\'s \$5 \\ a'");
      expect(DartText.literal('a\nb'), r"'a\nb'");
    });

    test('reflows a description to the page width, list items hanging', () {
      final lines = DartText.docLines(
        'A sentence that runs long enough to need a second line when it is written at\n'
        'the page width.\n'
        '\n'
        '- an item long enough to wrap onto a second line of the list, hanging under it\n'
        '  and its continuation.',
        2,
      );
      expect(lines, [
        '  /// A sentence that runs long enough to need a second line when it is written',
        '  /// at the page width.',
        '  ///',
        '  /// - an item long enough to wrap onto a second line of the list, hanging',
        '  ///   under it and its continuation.',
      ]);
      expect(lines.every((line) => line.length <= DartText.width), isTrue);
    });

    test('takes a deprecation from the first sentence', () {
      expect(DartText.firstSentence('Old. Use the new one.\n\nMore.'), 'Old.');
    });

    test('writes the article a word takes by its sound', () {
      for (final word in [
        'AgentErrorCode',
        'Invoice',
        'OrganizationRole',
        'UnknownAgentRunEvent',
        'UpdateParams',
        'int',
        'itinerary.created',
        'HtmlPage',
        'SDKVersion',
        'hour',
      ]) {
        expect(DartText.article(word), 'an', reason: word);
      }
      for (final word in [
        'WaypointIcon',
        'String',
        'UsageMetric',
        'UnitLength',
        'UniqueId',
        'UrlTemplate',
        'URLTemplate',
        'European',
        'OneOff',
        'collection.updated',
        'Map<String, Object?>',
      ]) {
        expect(DartText.article(word), 'a', reason: word);
      }
    });
  });

  group('layout', () {
    test('keeps what fits on one line', () {
      expect(layout(const Call('f', [Atom('a'), Named('b', Atom('c'))]), 0), [
        'f(a, b: c)',
      ]);
    });

    test('splits a collection holding another, as dart format does', () {
      expect(
        layout(
          const Collection.braces([
            Named("'a'", Collection.list([Atom('1')])),
          ]),
          0,
        ),
        ['{', "  'a': [1],", '}'],
      );
    });

    test('splits type arguments one to a line', () {
      final type = Generic.parse(
        'core.Future<Response<core.List<core.String>, core.Object?>>',
      );
      expect(
        type.flat,
        'core.Future<Response<core.List<core.String>, core.Object?>>',
      );
      expect(layout(type, 0, lead: '${'x' * 60} '), [
        '${'x' * 60} core.Future<',
        '  Response<core.List<core.String>, core.Object?>',
        '>',
      ]);
    });
  });

  group('PrintedTree', () {
    late Directory directory;
    setUp(
      () => directory = Directory.systemTemp.createTempSync('printed_tree'),
    );
    tearDown(() => directory.deleteSync(recursive: true));

    test('lists what drifted and what is stale, and writes them away', () {
      final tree = PrintedTree(
        files: {'out/a.dart': 'a', 'out/b.dart': 'b'},
        directories: ['out'],
      );
      File(p.join(directory.path, 'out', 'a.dart'))
        ..createSync(recursive: true)
        ..writeAsStringSync('changed');
      File(p.join(directory.path, 'out', 'old', 'c.dart'))
        ..createSync(recursive: true)
        ..writeAsStringSync('c');
      File(p.join(directory.path, 'kept.dart')).writeAsStringSync('kept');
      expect(tree.drifted(directory.path), ['out/a.dart', 'out/b.dart']);
      expect(tree.stale(directory.path), ['out/old/c.dart']);
      expect(tree.write(directory.path), (written: 2, removed: 1));
      expect(tree.drifted(directory.path), isEmpty);
      expect(tree.stale(directory.path), isEmpty);
      expect(
        Directory(p.join(directory.path, 'out', 'old')).existsSync(),
        isFalse,
      );
      expect(File(p.join(directory.path, 'kept.dart')).existsSync(), isTrue);
    });
  });
}
