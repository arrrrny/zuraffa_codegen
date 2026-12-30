import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:build/build.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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
///
/// The fake models the [BuildStep] members the builder must use —
/// [BuildStep.inputId], [BuildStep.readAsString], [BuildStep.allowedOutputs]
/// and [BuildStep.writeAsString] (zuraffa_codegen#2044) — so a builder that
/// ignores the build graph, or writes somewhere other than its declared
/// output, fails loudly instead of slipping through a `noSuchMethod` catch-all.
class _FakeBuildStep implements BuildStep {
  _FakeBuildStep({AssetId? input, String content = ''})
      : input = input ?? AssetId('sample', 'chain.yaml'),
        content = content;

  final AssetId input;
  final String content;
  final List<AssetId> written = <AssetId>[];
  final Map<AssetId, String> writtenContents = <AssetId, String>{};

  @override
  AssetId get inputId => input;

  @override
  Future<String> readAsString(AssetId id, {Encoding encoding = utf8}) async {
    if (id != input) {
      throw StateError('readAsString on an unexpected asset: $id');
    }
    return content;
  }

  @override
  Iterable<AssetId> get allowedOutputs =>
      <AssetId>[AssetId('sample', 'out.zfa_make.stamp')];

  @override
  Future<void> writeAsString(
    AssetId id,
    FutureOr<String> contents, {
    Encoding encoding = utf8,
  }) async {
    written.add(id);
    writtenContents[id] = await contents;
  }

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

    test('fails the build with a ZfaMisuseError when the make outcome exits non-zero', () async {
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
              return const MakeOutcome(
                exitCode: 1,
                lines: ['error: the emitter blew up'],
              );
            },
      );

      await expectLater(
        builder.build(_FakeBuildStep()),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('make failed (exit 1)'),
          ),
        ),
      );
    });

    test('buildExtensions maps only .chain.yaml to the stamp output', () {
      expect(
        MakeBuilder(steps: const []).buildExtensions,
        equals({'.chain.yaml': ['.zfa_make.stamp']}),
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

    test('reads the chain from the BuildStep input when no chainFile/chain is given', () async {
      final root = Directory.systemTemp.createTempSync('zfa_builder_input_');
      addTearDown(() => root.deleteSync(recursive: true));
      final fake = _FakeBuildStep(
        input: AssetId('sample', 'product.chain.yaml'),
        content: 'steps:\n  - plugin: entity\n    target: Widget\n',
      );

      final builder = makeBuilder(BuilderOptions({'root': root.path}));
      await builder.build(fake);

      expect(
        File('${root.path}/lib/src/domain/entities/widget/widget.dart'),
        isFile,
      );
      expect(fake.written.single, AssetId('sample', 'out.zfa_make.stamp'));
      expect(fake.writtenContents[fake.written.single], contains('widget.dart'));
    });
  });
}