/// `ContractSkewAudit` — the tree-level `ZFA008` UI/store contract audit.
///
/// A dynamic-UI screen is a contract spread over the screen JSON, the codec
/// registry beside it, and the `@ZorphyEntity` / `@ZorphyState` models its
/// binding URIs address. These tests pin each disagreement against a temp
/// tree, so the RED phase fails on the missing audit and the GREEN phase
/// proves every axis.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/contract_skew_audit.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_contract_skew_test_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void write(String relPath, String content) {
    final file = File(p.join(root.path, relPath));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  List<ContractSkewFinding> findings() =>
      ContractSkewAudit(root: root.path).findings();

  /// The `$User` entity spec: id/name/address fields.
  const user = '''
@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
  String get name;
  String get address;
}
''';

  /// The `$OrderState` state spec: orders/query fields.
  const orderState = '''
@ZorphyState()
abstract class \$OrderState {
  List<String> get orders;
  String get query;
}
''';

  /// One screen document with [bindings] attached to a text node.
  String screen({
    List<String> bindings = const [],
    List<String> compareAtBindings = const [],
    Map<String, Object?> localParams = const {'query': ''},
    String contractId = 'home.root',
  }) => jsonEncode({
    'screenId': 'home',
    'title': 'Home',
    'schemaVersion': 8,
    'initialLocalParams': localParams,
    'root': {
      'nodeType': 'zfa_column_node',
      'contractId': contractId,
      'children': [
        for (final binding in bindings)
          {
            'nodeType': 'zfa_text_node',
            'contractId': 'home.root.$binding',
            'bind': binding,
          },
        for (final binding in compareAtBindings)
          {
            'nodeType': 'zfa_text_node',
            'contractId': 'home.compare.$binding',
            'compareAtBind': binding,
          },
      ],
    },
  });

  String registry(Set<String> contractIds) =>
      '''
final class HomeUiCodecRegistry {
  const HomeUiCodecRegistry._();
  static const Map<String, String> codecs = {
${[for (final id in contractIds) "    '$id': 'node',"].join('\n')}
  };
}
''';

  group('clean tree', () {
    test('accepts binding URIs the models and local params declare', () {
      write('lib/src/domain/user.dart', user);
      write('lib/src/domain/order_state.dart', orderState);
      write(
        'lib/src/presentation/home_screen.json',
        screen(
          bindings: [
            'store:User/42/name',
            'store:User/42/address',
            'store-query:User?where=%7B%22status%22%3A%22open%22%7D',
            'domain:/orders',
            'ui:/query',
          ],
        ),
      );

      expect(findings(), isEmpty);
    });

    test('accepts a tree with no screen document at all', () {
      write('lib/src/domain/user.dart', user);

      expect(findings(), isEmpty);
    });
  });

  group('binding skew', () {
    setUp(() {
      write('lib/src/domain/user.dart', user);
      write('lib/src/domain/order_state.dart', orderState);
    });

    test('rejects a store binding to an undeclared entity', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store:Product/1/name']),
      );

      final found = findings();
      expect(found, hasLength(1));
      expect(found.single.message, contains('"Product"'));
      expect(found.single.path, 'lib/src/presentation/home_screen.json');
    });

    test('rejects a store binding to a field the entity does not declare', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store:User/42/price']),
      );

      final found = findings();
      expect(found, hasLength(1));
      expect(found.single.message, contains('User.price'));
    });

    test('rejects a store binding without a principal key', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store:User']),
      );

      expect(findings().single.message, contains('has no principal key'));
    });

    test('rejects a domain binding to an undeclared state field', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['domain:/checkout']),
      );

      expect(findings().single.message, contains('"checkout"'));
    });

    test('rejects a ui binding to an undeclared local param', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['ui:/email']),
      );

      expect(findings().single.message, contains('"email"'));
    });

    test('rejects an unknown binding scheme', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['session:/user']),
      );

      expect(findings().single.message, contains('unknown scheme "session"'));
    });

    test('rejects a binding with no scheme', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['User/42/name']),
      );

      expect(findings().single.message, contains('has no scheme'));
    });

    test('checks only the pointer root segment', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store:User/42/address/city']),
      );

      expect(findings(), isEmpty);
    });

    test('checks compareAtBind like bind', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(compareAtBindings: ['store:User/42/price']),
      );

      final found = findings();
      expect(found, hasLength(1));
      expect(found.single.message, contains('User.price'));
    });

    test('rejects a pointer segment that is not valid percent-encoding', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store:User/1/na%FFme']),
      );

      final found = findings();
      expect(found, hasLength(1));
      expect(found.single.message, contains('not valid percent-encoded text'));
    });
  });

  group('contractId skew', () {
    test('rejects a duplicated contractId', () {
      write(
        'lib/src/presentation/home_screen.json',
        jsonEncode({
          'screenId': 'home',
          'root': {
            'nodeType': 'zfa_column_node',
            'contractId': 'home.root',
            'children': [
              {'nodeType': 'zfa_text_node', 'contractId': 'home.root'},
            ],
          },
        }),
      );

      expect(
        findings().map((finding) => finding.message),
        contains('contractId "home.root" is declared more than once'),
      );
    });

    test('rejects a node without a contractId', () {
      write(
        'lib/src/presentation/home_screen.json',
        jsonEncode({
          'screenId': 'home',
          'root': {'nodeType': 'zfa_column_node'},
        }),
      );

      expect(findings().single.message, contains('no non-empty contractId'));
    });
  });

  group('codec registry skew', () {
    test('rejects a registry entry the document never renders', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(contractId: 'home.root'),
      );
      write(
        'lib/src/presentation/home_ui_codec_registry.dart',
        registry({'home.root', 'home.ghost'}),
      );

      final found = findings();
      expect(found, hasLength(1));
      expect(found.single.message, contains('"home.ghost"'));
    });

    test('rejects a rendered contractId the registry omits', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(contractId: 'home.root'),
      );
      write('lib/src/presentation/home_ui_codec_registry.dart', registry({}));

      final found = findings();
      expect(found, hasLength(1));
      expect(found.single.message, contains('"home.root"'));
    });

    test('accepts a registry that agrees with the document', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(contractId: 'home.root'),
      );
      write(
        'lib/src/presentation/home_ui_codec_registry.dart',
        registry({'home.root'}),
      );

      expect(findings(), isEmpty);
    });

    test('rejects a registry that declares no literal codecs map', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(contractId: 'home.root'),
      );
      write(
        'lib/src/presentation/home_ui_codec_registry.dart',
        'final class HomeUiCodecRegistry {\n'
            '  const HomeUiCodecRegistry._();\n'
            '}\n',
      );

      expect(findings().single.message, contains('no literal "codecs" map'));
    });
  });

  group('malformed documents', () {
    test('rejects invalid JSON', () {
      write('lib/src/presentation/home_screen.json', '{not json');

      expect(findings().single.message, contains('not valid JSON'));
    });

    test('rejects a non-object document', () {
      write('lib/src/presentation/home_screen.json', '[]');

      expect(findings().single.message, contains('not a JSON object'));
    });
  });

  group('BoundaryHygieneAuditor wiring', () {
    test('raises ZFA008 for a skewed screen document', () {
      write('lib/src/domain/user.dart', user);
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store:Product/1/name']),
      );

      final violations = BoundaryHygieneAuditor(root: root.path)
          .audit()
          .where((violation) => violation.code == 'ZFA008')
          .toList();

      expect(violations, hasLength(1));
      expect(violations.single.path, contains('home_screen.json'));
    });

    test('a source-only audit never raises ZFA008', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store:Product/1/name']),
      );

      final violations = BoundaryHygieneAuditor(root: root.path)
          .auditSource(source: 'class A {}', filePath: 'lib/src/a.dart');

      expect(violations.where((v) => v.code == 'ZFA008'), isEmpty);
    });
  });

  group('bare scheme pointers (plan item 1 / acceptance 1)', () {
    setUp(() {
      write('lib/src/domain/user.dart', user);
      write('lib/src/domain/order_state.dart', orderState);
    });

    test('rejects a bare domain: binding', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['domain:']),
      );

      expect(findings(), hasLength(1));
      expect(findings().single.message, contains('bare'));
    });

    test('rejects a bare ui:/ binding', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['ui:/']),
      );

      expect(findings(), hasLength(1));
      expect(findings().single.message, contains('bare'));
    });

    test('rejects domain:/ and ui: with empty pointers', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['domain:/', 'ui:']),
      );

      expect(findings(), hasLength(2));
      for (final finding in findings()) {
        expect(finding.message, contains('bare'));
      }
    });
  });

  group('store-query validation (plan item 2 / acceptance 2)', () {
    setUp(() {
      write('lib/src/domain/user.dart', user);
    });

    test('rejects a store-query with a malformed where', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store-query:User?where=not-json']),
      );

      expect(findings(), hasLength(1));
      expect(findings().single.message, contains('where'));
    });

    test('rejects a store-query with a non-object sort', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store-query:User?sort=5']),
      );

      expect(findings(), hasLength(1));
      expect(findings().single.message, contains('sort'));
    });

    test('rejects a store-query with an unknown entity', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(bindings: ['store-query:Unknown?where=x']),
      );

      expect(findings(), hasLength(1));
      expect(findings().single.message, contains('Unknown'));
    });

    test('accepts a well-formed store-query', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(
          bindings: [
            'store-query:User?where=%7B%22a%22%3A1%7D&sort=%7B%22field%22%3A%22name%22%7D',
          ],
        ),
      );

      expect(findings(), isEmpty);
    });
  });

  group(
    'initialLocalParams is not walked as UI (plan item 3 / acceptance 3)',
    () {
      test('does not read nodeType inside initialLocalParams as a UI node', () {
        write('lib/src/domain/user.dart', user);
        write('lib/src/domain/order_state.dart', orderState);
        write(
          'lib/src/presentation/home_screen.json',
          screen(
            localParams: {
              'query': '',
              'data': {
                'nodeType': 'zfa_text_node',
                'nested': {'nodeType': 'x'},
              },
            },
            bindings: ['domain:/orders'],
          ),
        );

        expect(findings(), isEmpty);
      });

      test('still rejects a real node without a contractId', () {
        write(
          'lib/src/presentation/home_screen.json',
          jsonEncode({
            'screenId': 'home',
            'schemaVersion': 8,
            'initialLocalParams': {'query': ''},
            'root': {
              'nodeType': 'zfa_column_node',
              'contractId': 'home.root',
              'children': [
                {'nodeType': 'zfa_text_node'}, // a real node, no contractId
              ],
            },
          }),
        );

        expect(findings(), hasLength(1));
        expect(findings().single.message, contains('no non-empty contractId'));
      });
    },
  );

  group('codec registry literal keys (plan item 4 / ground truth)', () {
    test('accepts a registry with a top-level const codecs map', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(contractId: 'home.root'),
      );
      write(
        'lib/src/presentation/home_ui_codec_registry.dart',
        'const codecs = {\n'
            "  'home.root': 'node',\n"
            '};\n',
      );

      expect(findings(), isEmpty);
    });

    test('rejects a registry with a non-literal codec key', () {
      write(
        'lib/src/presentation/home_screen.json',
        screen(contractId: 'home.root'),
      );
      write('lib/src/presentation/home_ui_codec_registry.dart', '''
final class R {
  static final Map<String, String> codecs = {
    'home.root': 'node',
    dynamicKey: 'node2',
  };
}
''');

      expect(findings(), isNotEmpty);
    });
  });

  group(
    'stateFields indexing (ground truth; plan/acceptance scope it out)',
    () {
      test(
        'accepts a domain field declared by any state (flat domain root)',
        () {
          write('lib/src/domain/user.dart', user);
          write('lib/src/domain/order_state.dart', orderState);
          write(
            'lib/src/presentation/home_screen.json',
            screen(bindings: ['domain:/orders']), // orders is on $OrderState
          );

          expect(findings(), isEmpty);
        },
      );

      test('rejects a domain field declared by no state', () {
        write('lib/src/domain/user.dart', user);
        write('lib/src/domain/order_state.dart', orderState);
        write(
          'lib/src/presentation/home_screen.json',
          screen(bindings: ['domain:/cartTotal']),
        );

        expect(findings(), hasLength(1));
        expect(findings().single.message, contains('cartTotal'));
      });
    },
  );
}
