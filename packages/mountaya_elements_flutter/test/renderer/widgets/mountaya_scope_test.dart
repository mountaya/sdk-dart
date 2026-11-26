import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/mountaya_scope.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

void main() {
  testWidgets('no scope above answers the standard one', (tester) async {
    ElementsScope? scope;
    ElementTokens? tokens;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          scope = MountayaScope.of(context);
          tokens = MountayaScope.tokensOf(context);
          return const SizedBox();
        },
      ),
    );
    expect(scope, ElementsScope.standard);
    expect(tokens, ElementTokens.standard);
  });

  testWidgets('a nested scope narrows the outer one', (tester) async {
    ElementsScope? scope;
    ThemeScheme? scheme;
    await tester.pumpWidget(
      MountayaScope(
        statement: const ElementsScopeStatement(
          language: rest_schema.Language.fr,
        ),
        scheme: ThemeScheme.dark,
        child: MountayaScope(
          child: Builder(
            builder: (context) {
              scope = MountayaScope.of(context);
              scheme = MountayaScope.schemeOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(scope?.language, 'fr');
    expect(scheme, ThemeScheme.dark);
  });
}
