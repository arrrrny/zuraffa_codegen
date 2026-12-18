/// Pairs with `lib/src/mcp/mcp_durable_tools.dart`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_durable_tools.dart';

void main() {
  late Directory root;
  late McpDurableTools tools;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mcp-durable-tools-');
    tools = McpDurableTools(workingDirectory: root);
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  Object? structured(Map<String, Object?> response) =>
      (response['result'] as Map<String, Object?>?)?['structuredContent'];

  group('McpDurableTools.generateUseCase', () {
    test('emits a use case and writes outputPath', () async {
      final response = await tools.generateUseCase(1, {
        'name': 'OrderCheckout',
        'inputType': 'OrderInput',
        'outputType': 'OrderReceipt',
        'executeExpression': 'repository.checkout(input, context)',
        'outputPath': 'lib/domain/order_checkout_usecase.g.dart',
      });
      final payload = structured(response) as Map<String, Object?>;
      expect(payload['className'], 'OrderCheckoutUseCase');
      expect(payload['isDurable'], isFalse);
      expect(payload['code'], contains('class OrderCheckoutUseCase'));
      final written = payload['writtenPath'] as String;
      // The writer answers a resolved path, so compare against a resolved
      // root: on macOS the temp directory sits under `/var`, a symlink to
      // `/private/var`, and the unresolved spelling is not a prefix of it.
      expect(
        p.isWithin(Directory(root.path).resolveSymbolicLinksSync(), written),
        isTrue,
      );
      expect(File(written).existsSync(), isTrue);
    });

    test(
      'a missing required argument is an invalid_arguments failure',
      () async {
        final response = await tools.generateUseCase(1, {'name': 'Order'});
        final payload = structured(response) as Map<String, Object?>;
        expect(payload['code'], 'invalid_arguments');
        expect(
          payload['fixHint'],
          '--> fix: pass a PascalCase name, an inputType and an '
          'outputType; dependencies name interfaces, never `*Impl`.',
        );
      },
    );

    test('an outputPath outside the working directory is refused', () async {
      await expectLater(
        tools.generateUseCase(1, {
          'name': 'OrderCheckout',
          'inputType': 'OrderInput',
          'outputType': 'OrderReceipt',
          'executeExpression': 'repository.checkout(input, context)',
          'outputPath': '../escape.g.dart',
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('McpDurableTools.generateBootstrap', () {
    test('emits a bootstrap describing its registered tasks', () async {
      final response = await tools.generateBootstrap(1, {
        'className': 'AppBootstrap',
        'backend': 'in_memory',
        'tasks': [
          {'taskName': 'OrderCheckout'},
        ],
      });
      final payload = structured(response) as Map<String, Object?>;
      expect(payload['className'], 'AppBootstrap');
      expect(payload['backend'], 'in_memory');
      expect(payload['registeredTasks'], ['OrderCheckout']);
    });

    test('an unsupported backend is an invalid_arguments failure', () async {
      final response = await tools.generateBootstrap(1, {'backend': 'nope'});
      final payload = structured(response) as Map<String, Object?>;
      expect(payload['code'], 'invalid_arguments');
    });
  });

  group('McpDurableTools.proofCheck', () {
    test(
      'a missing project directory is a project_not_found failure',
      () async {
        final response = await tools.proofCheck(1, {
          'projectPath': p.join(root.path, 'missing'),
        });
        final payload = structured(response) as Map<String, Object?>;
        expect(payload['code'], 'project_not_found');
        expect(payload['message'], contains('no directory at'));
        expect(payload['message'], contains(p.join(root.path, 'missing')));
        expect(
          payload['fixHint'],
          '--> fix: pass an existing Dart/Flutter project root in '
          '`projectPath`.',
        );
      },
    );

    test('a non-string projectPath is an invalid_arguments failure', () async {
      final response = await tools.proofCheck(1, {'projectPath': 7});
      final payload = structured(response) as Map<String, Object?>;
      expect(payload['code'], 'invalid_arguments');
    });

    test('a failing project names every finding in the failure text', () async {
      final source = File(p.join(root.path, 'lib', 'src', 'annotated.dart'))
        ..createSync(recursive: true)
        ..writeAsStringSync('// ignore: unused_element\nvoid annotated() {}\n');
      final response = await tools.proofCheck(1, {'projectPath': root.path});
      final result = response['result'] as Map<String, Object?>;
      expect(result['isError'], isTrue);
      final content = result['content'] as List<Object?>;
      final text = (content.single as Map<String, Object?>)['text'] as String;
      expect(text, startsWith('FAIL (1 finding(s)):\n'));
      expect(
        text,
        contains('[ZFA014] ERROR ${p.relative(source.path, from: root.path)}'),
      );
    });
  });
}
