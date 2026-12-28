import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';

import '../../core/builder/factories/locked_zorphy_annotation.dart';
import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the state emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#509).
///
/// The per-plugin suite asserts substrings and `parseString(...).errors.isEmpty`
/// — syntax, never semantics. The combined fixture in
/// `test/plugins/compiles_clean_test.dart` hoists every part's imports into one
/// file beside local stubs, so a part that names the entity without importing
/// its library still compiles there: the stub is in scope. That is exactly how
/// `zfa make state:PoolTask` shipped parts that reference `PoolTask` while
/// importing only `zuraffa` and `zorphy_annotation`.
///
/// This gate writes each part at its real colocated path
/// (`lib/src/features/product/`), lets its own relative entity import resolve to
/// a real library (`lib/src/domain/entities/product/`), and runs
/// `dart analyze --fatal-infos` over the result. The redundant
/// `zorphy_annotation` import is an info, so `--fatal-infos` is what makes it
/// fail rather than slip through on exit 0.
void main() {
  test('state pair emits Dart dart analyze --fatal-infos accepts', () {
    final coreRoot = zuraffaCorePackageRoot();
    // The gate must hold the line in CI, never silently skip. A missing kernel
    // root is a hard failure, not a skip.
    expect(
      coreRoot,
      isNotNull,
      reason:
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved kernel dependency',
    );

    final temp = Directory.systemTemp.createTempSync('zcg_state_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final emitted = emitFacade(workspace: temp, coreRoot: coreRoot!);
    final app = Directory('${temp.path}/app')..createSync();
    final lib = Directory('${app.path}/lib')..createSync(recursive: true);
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      '${facadeConsumerPubspec(name: 'zcg_state_compiles', emitted: emitted, coreRoot: coreRoot, extraDependencies: {'zorphy_annotation': lockedZorphyAnnotation()})}\n'
      'dev_dependencies:\n'
      '  lints: any\n',
    );
    // The consuming app's strict gate: lints recommended plus the rule it
    // enables, over strict raw types (zuraffa_codegen#643).
    File('${app.path}/analysis_options.yaml').writeAsStringSync(_strictLints);

    // The entity library the emitted relative import must resolve to:
    // lib/src/features/product/../../domain/entities/product/product.dart.
    final entity = File('${lib.path}/src/domain/entities/product/product.dart')
      ..createSync(recursive: true);
    entity.writeAsStringSync(_entitySource);

    // An intent slice is part of the gate: the per-intent `AsyncSlice<T>`
    // getters are emitted Dart, so they must compile against the kernel too
    // (zuraffa_codegen#639).
    const feature = VpcFeature(
      entity: 'Product',
      feature: 'product',
      intents: [
        VpcIntent(
          name: 'Approve',
          usecase: 'ApproveUseCase',
          resultType: 'bool',
          slice: 'approveSlice',
        ),
      ],
    );
    final plugin = StatePlugin();
    final featureDir = Directory('${lib.path}/src/features/product')
      ..createSync(recursive: true);
    for (final entry in {
      'product_domain_state.zfa.dart': plugin.emitDomainState(
        feature,
        coreVersion: resolvedCoreVersion(),
      ),
      'product_ui_state.zfa.dart': plugin.emitUiState(
        feature,
        coreVersion: resolvedCoreVersion(),
      ),
    }.entries) {
      File('${featureDir.path}/${entry.key}').writeAsStringSync(entry.value);
      // The generated part is zorphy's output, not this emitter's. It is
      // materialized with the patch-wire surface a real `@ZorphyState` carrying
      // a `ZorphyPatch<Entity>` field emits, because the library's imports must
      // make every symbol the part names reachable (zuraffa_codegen#643): an
      // empty `part of` file (issue #546) proves the part directive but not the
      // import surface.
      File('${featureDir.path}/${StatePlugin.zorphyPartOf(entry.key)}')
          .writeAsStringSync(_zorphyPartSource(entry.key));
    }

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted state parts do not compile:\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );
  });
}

/// The zorphy-generated sibling of [library], carrying the patch-wire surface
/// a `@ZorphyState` with a `ZorphyPatch<Entity>` field emits.
///
/// The library imports the zuraffa facade; every symbol here must be reachable
/// through that facade (or an import beside it) for the pair to compile.
String _zorphyPartSource(String library) =>
    '''
part of '$library';

final String patchWireOpsKey = ZorphyPatchWire.opsKey;
final PatchValue<Object?> patchValue = PatchValue<Object?>.unchanged();
final Type stateBaseType = ZorphyStateBase;
final Type boundedWireType = ZorphyBoundedWireEncodable;
final ZorphyBoundaryResult<Object?> boundaryOk = BoundaryOk<Object?>(0);
final ZorphyBoundaryResult<Object?> boundaryErr = BoundaryErr<Object?>(
  targetType: 'Object',
  violations: const <FieldViolation>[],
);
''';

/// The consumer's analysis gate: lints recommended plus the extra rule the
/// `zuraffa_agent` checkout enables, over strict type checking.
const _strictLints = '''
include: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    - avoid_redundant_argument_values
''';

/// The entity the emitted state pair is parameterized over. The generator never
/// emits it; the fixture supplies the marker interface shape the kernel bound
/// (`T extends ZorphyEntityBase`) requires.
const _entitySource = r'''
import 'package:zuraffa/zuraffa.dart';

class Product implements ZorphyEntityBase<Object> {
  const Product();

  // `zorphy_annotation` 3.7.0 requires the wire encoder on the base, with the
  // recursion policy across a generic hop. The stub carries no fields.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      const <String, Object?>{};
}
''';
