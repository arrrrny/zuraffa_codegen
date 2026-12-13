import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';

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
      facadeConsumerPubspec(
        name: 'zcg_state_compiles',
        emitted: emitted,
        coreRoot: coreRoot,
      ),
    );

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
      'product_domain_state.zfa.dart': plugin.emitDomainState(feature),
      'product_ui_state.zfa.dart': plugin.emitUiState(feature),
    }.entries) {
      File('${featureDir.path}/${entry.key}').writeAsStringSync(entry.value);
      // The generated part is zorphy's output, not this emitter's: an empty
      // `part of` file keeps the library analyzable and satisfies the part
      // directive the spec now carries (issue #546).
      File('${featureDir.path}/${StatePlugin.zorphyPartOf(entry.key)}')
          .writeAsStringSync("part of '${entry.key}';\n");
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
