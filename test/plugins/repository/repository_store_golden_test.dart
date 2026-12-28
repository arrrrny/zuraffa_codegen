import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';

import '../../support/zuraffa_core_gate.dart';

/// Golden pins for the store-binding axes (zuraffa_codegen#231, #400).
///
/// Each case is a **checked-in entity fixture** emitted through the same
/// `pluginFromStep` path the CLI uses, byte-deterministic, and pinned against
/// the golden copies under its fixture directory:
///
///  * `store_product` — a 3-field entity (`id` / `name` / `price`) with a
///    scalar principal key, emitted with `--store --persistence=sqlite --sync`
///    (the zuraffa_codegen#231 acceptance).
///  * `store_listing` — a composite principal key (`[#sellerId, #sku]`)
///    emitted with `--store --persistence=sqlite`: the point read, `patch` and
///    `delete` take zorphy's generated `ListingKey` record, never a `String`
///    (zuraffa_codegen#400).
///
/// A golden, not a `contains(...)` suite: the per-factory tests assert
/// fragments, and a fragment suite is exactly how an emitter ships a body that
/// names a member the kernel does not have (AGENTS.md rule 15). These bytes are
/// the ones the compiles-clean gate then analyzes.
const Map<String, Object?> _threeFieldEntity = <String, Object?>{
  'principalKey': 'id',
  'fields': <String, Object?>{'id': 'String', 'name': 'String', 'price': 'int'},
};

/// A composite identity: the key is the `ListingKey` record the zorphy CLI
/// generates for `principalKey: [#sellerId, #sku]`.
const Map<String, Object?> _compositeEntity = <String, Object?>{
  'principalKey': <String>['sellerId', 'sku'],
  'fields': <String, Object?>{
    'sellerId': 'String',
    'sku': 'String',
    'title': 'String',
  },
};

/// The step the zuraffa_codegen#231 acceptance command line produces:
/// `zfa make repository:Product --store --persistence=sqlite --sync`.
final MakeStep _acceptanceStep = MakeStep(
  plugin: 'repository',
  target: 'Product',
  spec: const <String, Object?>{
    ..._threeFieldEntity,
    'store': true,
    'persistence': 'sqlite',
    'sync': true,
  },
);

/// The step the zuraffa_codegen#400 acceptance produces:
/// `zfa make repository:Listing --store --persistence=sqlite`.
final MakeStep _compositeStep = MakeStep(
  plugin: 'repository',
  target: 'Listing',
  spec: const <String, Object?>{
    ..._compositeEntity,
    'store': true,
    'persistence': 'sqlite',
  },
);

/// One pinned emission: the step and the fixture directory its goldens live in.
class _Case {
  const _Case({
    required this.label,
    required this.step,
    required this.fixtures,
  });

  final String label;
  final MakeStep step;
  final String fixtures;
}

final List<_Case> _cases = <_Case>[
  _Case(
    label: 'the scalar-key entity',
    step: _acceptanceStep,
    fixtures: 'test/plugins/repository/fixtures/store_product',
  ),
  _Case(
    label: 'the composite-key entity',
    step: _compositeStep,
    fixtures: 'test/plugins/repository/fixtures/store_listing',
  ),
];

Future<List<FileOperation>> _emit(MakeStep step) async {
  final plugin = pluginFromStep(step);
  final fs = InMemoryFileSystem();
  final coreVersion = zuraffaCoreVersion();
  if (coreVersion != null) {
    // Pin the resolved kernel in the lock so the emitter gates the redundant
    // `zorphy_annotation` import the way a real checkout does (dev.68+).
    fs.seed(
      'pubspec.lock',
      'packages:\n'
          '  zuraffa_core:\n'
          '    dependency: "direct main"\n'
          '    version: "$coreVersion"\n'
          'version: 1\n',
    );
  }
  final plan = await plugin.plan(GenerationContext.create(fileSystem: fs));
  return plan.operations;
}

/// The fixture file a generated path is pinned against.
///
/// The golden carries a `.golden` extension, not `.dart`: `test/**` is analyzed
/// by the repo gate (`dart analyze lib bin test --fatal-infos`), and emitted
/// output names the app's own entity, repository and adapter types — inside this
/// package every one of those is an unresolved identifier. The bytes are the
/// deliverable; the compiles-clean gate is what proves they compile, against a
/// throwaway package that really provides those types.
String _fixtureFor(_Case testCase, String path) =>
    '${testCase.fixtures}/${path.split('/').skip(1).join('_')}.golden';

void main() {
  test('the entity fixtures declare the fields they are emitted for', () {
    expect(_threeFieldEntity['fields'], hasLength(3));
    expect(_compositeEntity['fields'], hasLength(3));
  });

  for (final testCase in _cases) {
    group(testCase.label, () {
      test('the step emits one file per store axis', () async {
        final operations = await _emit(testCase.step);

        expect(
          operations.map((FileOperation op) => op.path),
          containsAll(<String>[
            'lib/src/domain/repositories/'
                '${testCase.step.target!.toLowerCase()}_repository.dart',
            'lib/src/data/datasources/'
                'store_${testCase.step.target!.toLowerCase()}_data_source.dart',
            'lib/src/di/${testCase.step.target!.toLowerCase()}_registration.dart',
          ]),
        );
      });

      test(
        'every emitted file matches its checked-in golden byte for byte',
        () async {
          final operations = await _emit(testCase.step);

          for (final operation in operations) {
            final golden = File(_fixtureFor(testCase, operation.path));
            expect(
              golden.existsSync(),
              isTrue,
              reason: 'no golden pinned for ${operation.path} (${golden.path})',
            );
            expect(
              operation.content,
              golden.readAsStringSync(),
              reason:
                  'the emission of ${operation.path} drifted from '
                  '${golden.path}; only re-pin the golden when the change is '
                  'the one you mean',
            );
          }
        },
      );

      test(
        're-emitting the same step is byte-identical (deterministic)',
        () async {
          final first = await _emit(testCase.step);
          final second = await _emit(testCase.step);

          expect(second.length, first.length);
          for (var i = 0; i < first.length; i++) {
            expect(second[i].path, first[i].path);
            expect(second[i].content, first[i].content);
          }
        },
      );

      test('the golden directory carries no file the emitter stopped '
          'producing', () async {
        final emitted = {
          for (final operation in await _emit(testCase.step))
            _fixtureFor(testCase, operation.path),
        };
        final pinned = Directory(testCase.fixtures)
            .listSync()
            .whereType<File>()
            .map((File file) => p.normalize(file.path))
            .where((String path) => path.endsWith('.golden'))
            .toSet();

        expect(
          pinned.difference(emitted.map(p.normalize).toSet()),
          isEmpty,
          reason:
              'a pinned golden is no longer emitted — delete it in the '
              'same PR',
        );
      });
    });
  }
}
