import 'dart:io';

import 'package:build/build.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/make_builder.dart';

import '../support/consumer_package.dart';

import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

import '../support/file_matchers.dart';

/// `dart run build_runner build` is the third adapter over the one `MakeRunner`
/// seam (zuraffa_codegen#124). These prove the builder DRIVES that seam — the
/// runner is invoked with the chain, and a real builder writes the files —
/// without standing up a full `build_runner` process (the merge gate owns that
/// whole-suite run).
class _FakeBuildStep implements BuildStep {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(
    'build() touched an unexpected BuildStep member: ${invocation.memberName}',
  );
}

void main() {
  group('MakeBuilder', () {
    test('drives the injected MakeRunner with the chain and root', () async {
      final calls = <({List<MakeStep> steps, String root})>[];
      final builder = MakeBuilder(
        steps: const [MakeStep(plugin: 'entity', target: 'Product')],
        root: '/tmp/example',
        runner:
            ({
              required List<MakeStep> steps,
              required String root,
              bool withDeps = true,
              bool check = false,
              bool dryRun = false,
              bool keepSandbox = false,
            }) async {
              calls.add((steps: steps, root: root));
              return const MakeOutcome(exitCode: 0, lines: []);
            },
      );

      await builder.build(_FakeBuildStep());

      expect(calls, hasLength(1));
      expect(calls.single.root, '/tmp/example');
      expect(calls.single.steps.single.label, 'entity:Product');
    });

    test('a real builder writes the planned files through runMake', () async {
      final root = Directory.systemTemp.createTempSync('zfa_builder_');
      addTearDown(() => root.deleteSync(recursive: true));
      final builder = MakeBuilder(
        steps: const [MakeStep(plugin: 'entity', target: 'Product')],
        root: root.path,
      );

      await builder.build(_FakeBuildStep());

      expect(
        File('${root.path}/lib/src/domain/entities/product/product.dart'),
        isFile,
      );
    });
  });

  group('makeBuilder factory', () {
    test('reads the chainFile option into a working builder', () async {
      final root = Directory.systemTemp.createTempSync('zfa_builder_opt_');
      addTearDown(() => root.deleteSync(recursive: true));
      final chain = File('${root.path}/chain.yaml')
        ..writeAsStringSync('steps:\n  - plugin: entity\n    target: Widget\n');

      final builder = makeBuilder(
        BuilderOptions({'chainFile': chain.path, 'root': root.path}),
      );
      await builder.build(_FakeBuildStep());

      expect(
        File('${root.path}/lib/src/domain/entities/widget/widget.dart'),
        isFile,
      );
    });

    test('throws when neither chainFile nor chain is given', () {
      expect(
        () => makeBuilder(BuilderOptions.empty),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('inline chain preserves each step spec', () async {
      final root = Directory.systemTemp.createTempSync('zfa_builder_inline_');
      addTearDown(() => root.deleteSync(recursive: true));
      // The use-case make path resolves every type its spec names through the
      // analyzer (zuraffa_codegen#349).
      seedConsumerPackage(
        root,
        types: [
          'UpdateUpdateProduct',
          'Product',
          'UpdateProductIntent',
          'UpdateProductRepository',
        ],
      );

      final builder = makeBuilder(
        BuilderOptions({
          'root': root.path,
          'chain': [
            {
              'plugin': 'usecase',
              'target': 'UpdateProduct',
              'spec': {
                'outputType': 'Product',
                'identityFields': ['id'],
                'phases': [
                  {
                    'name': 'run',
                    'inputType': 'UpdateProductIntent',
                    'outputType': 'Product',
                    'serviceField': '_service',
                    'executeMethod': 'run',
                  },
                ],
              },
            },
          ],
        }),
      );
      await builder.build(_FakeBuildStep());

      // The usecase plugin generated against the spec payload, not an empty
      // spec — an empty spec would have thrown or emitted the wrong files.
      expect(
        File('${root.path}/lib/src/domain/usecases/update_product.dart'),
        isFile,
      );
    });
  });
}
