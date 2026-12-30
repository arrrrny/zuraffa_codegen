import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/form/form_plugin.dart';

import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the form emitter (AGENTS.md rule 4 / issue #64).
///
/// The per-plugin suite asserts substrings and `parseString(...).errors.isEmpty`
/// — syntax, never semantics — so an emitted slice that references an undeclared
/// member or mistypes a signal would still pass green. This gate writes the
/// emitted `zfa_form_slice.dart` into a real package and runs `dart analyze`
/// over it.
///
/// The slice is generic over the entity and references only `zuraffa` symbols
/// (`ZfaSignal`, `FieldViolation`, `ZorphyLens`), so the fixture supplies a
/// minimal entity stub — the one symbol the generator expects the host app to
/// provide. It analyzes against the facade this generator emits (issue #272),
/// not a published `zuraffa`: the symbols are in the kernel, but a facade that
/// stops re-exporting one is exactly the regression this gate must catch.
void main() {
  test('form slice emits compilable Dart', () {
    final coreRoot = zuraffaCorePackageRoot();
    // The gate must hold the line in CI, never silently skip (a hosted
    // dependency layout differs from the monorepo git checkout). A missing
    // kernel root is a hard failure, not a skip.
    expect(
      coreRoot,
      isNotNull,
      reason:
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved kernel dependency',
    );

    final temp = Directory.systemTemp.createTempSync('zcg_form_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final emitted = emitFacade(workspace: temp, coreRoot: coreRoot!);
    // The consumer is its own package, a SIBLING of the facade: analyzing the
    // shared parent would also analyze the facade's own tests.
    final app = Directory('${temp.path}/app')..createSync();
    final lib = Directory('${app.path}/lib')..createSync(recursive: true);
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      facadeConsumerPubspec(
        name: 'zcg_form_compiles',
        emitted: emitted,
        coreRoot: coreRoot,
      ),
    );

    final plugin = FormPlugin(spec: const FormSpec(entity: 'Product'));
    // Pass the locked target kernel so the emitted imports match it: on a
    // dev.68+ kernel the runtime barrel re-exports the zorphy surface, and the
    // direct zorphy import must be omitted (else --fatal-infos flags it as an
    // unnecessary_import). Mirrors the controller gate, which passes
    // coreVersion: zuraffaCoreVersion() (issue #2162).
    File('${lib.path}/zfa_form_slice.dart').writeAsStringSync(
      plugin.emitFormSlice(coreVersion: zuraffaCoreVersion()) + _entityStub,
    );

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

    // `--fatal-infos` (AGENTS.md rule 2): an emitted `unnecessary_question_mark`
    // / `unused_import` info must fail this gate, not slip through on exit 0.
    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not compile:\n${analyze.stdout}',
    );
  });
}

/// The concrete entity the emitted generic slice is parameterized over. The
/// generator never emits it, so the analyze fixture supplies the shape.
const _entityStub = r'''
class Product {
  const Product();
}
''';
