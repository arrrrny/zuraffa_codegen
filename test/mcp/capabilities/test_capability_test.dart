import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/test_capability.dart';

void main() {
  group('TestCapability unit (#46)', () {
    late TestCapability capability;

    setUp(() => capability = TestCapability());

    test('advertises the proof + mutation tools', () {
      final names = capability.tools.map((t) => t['name']).toList();
      expect(names, containsAll(['zfa_proof_verify', 'zfa_mutation_gate']));
    });

    test('zfa_proof_verify passes for a clean plan', () async {
      final result = await capability.call('zfa_proof_verify', {
        'entity': {
          'name': 'Product',
          'principalKey': 'id',
          'fields': [
            {'name': 'id', 'valueType': 'String'},
          ],
        },
      });

      expect(result['capability'], 'proof');
      expect(result['ok'], isTrue);
      expect(result['checks'], isA<List>());
    });

    test('zfa_proof_verify with no stack is not ok', () async {
      final result = await capability.call('zfa_proof_verify', {});
      expect(result['ok'], isFalse);
    });

    test('zfa_mutation_gate reports the pairing verdict', () async {
      final result = await capability.call('zfa_mutation_gate', {
        'repoRoot': '.',
      });

      expect(result['capability'], 'mutation');
      expect(result['pairingOk'], isA<bool>());
      expect(result['survived'], 0);
    });

    test('proofOf fails a plugin that plans no operations', () async {
      final result = await TestCapability.proofOf([
        _FakePlugin('empty', const GenerationPlan()),
      ], GenerationContext.create());

      expect(result['ok'], isFalse);
      expect(result['checks'], contains('empty: planned no operations'));
    });

    test('proofOf fails an operation with an empty path', () async {
      final result = await TestCapability.proofOf([
        _FakePlugin(
          'bad',
          const GenerationPlan(
            operations: [
              FileOperation(
                type: FileOperationType.create,
                path: '',
                content: 'x',
              ),
            ],
          ),
        ),
      ], GenerationContext.create());

      expect(result['ok'], isFalse);
      expect(result['checks'], contains('bad:'));
    });

    test('proofOf fails an operation with no content', () async {
      final result = await TestCapability.proofOf([
        _FakePlugin(
          'nocontent',
          const GenerationPlan(
            operations: [
              FileOperation(type: FileOperationType.create, path: 'a.dart'),
            ],
          ),
        ),
      ], GenerationContext.create());

      expect(result['ok'], isFalse);
    });
  });

  group('zfa_mutation_gate repoRoot resolution (#925)', () {
    late Directory sandbox;
    late String requestedRoot;
    late String fallbackRoot;

    setUp(() {
      sandbox = Directory.systemTemp.createTempSync('test-capability-');
      requestedRoot = p.join(sandbox.path, 'requested');
      fallbackRoot = p.join(sandbox.path, 'fallback');
      for (final root in [requestedRoot, fallbackRoot]) {
        Directory(root).createSync(recursive: true);
      }
      File(p.join(requestedRoot, 'lib', 'src', 'root_probe.dart'))
        ..createSync(recursive: true)
        ..writeAsStringSync('// probe');
    });

    tearDown(() => sandbox.deleteSync(recursive: true));

    test(
      'a non-empty repoRoot argument overrides the capability root',
      () async {
        final capability = TestCapability(repoRoot: fallbackRoot);

        final result = await capability.call('zfa_mutation_gate', {
          'repoRoot': '  $requestedRoot  ',
        });

        expect(result['unpaired'], ['lib/src/root_probe.dart']);
        expect(result['pairingOk'], isFalse);
      },
    );

    test(
      'a blank repoRoot argument falls back to the capability root',
      () async {
        File(p.join(fallbackRoot, 'lib', 'src', 'fallback_probe.dart'))
          ..createSync(recursive: true)
          ..writeAsStringSync('// probe');
        final capability = TestCapability(repoRoot: fallbackRoot);

        final result = await capability.call('zfa_mutation_gate', {
          'repoRoot': '   ',
        });

        expect(result['unpaired'], ['lib/src/fallback_probe.dart']);
        expect(result['pairingOk'], isFalse);
      },
    );
  });
}

/// A plugin whose [plan] is fixed, so the proof loop's failure branches can be
/// driven with plans the public argument path never produces.
final class _FakePlugin extends ZuraffaCodegenPlugin {
  _FakePlugin(this.id, this._plan);

  @override
  final String id;

  @override
  String get name => id;

  @override
  Set<Capability> get provides => const {};

  final GenerationPlan _plan;

  @override
  Future<GenerationPlan> plan(GenerationContext context) async => _plan;
}
