import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/form/form_plugin.dart';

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
/// provide.
void main() {
  test('form slice emits compilable Dart', () {
    final zuraffaRoot = _zuraffaPackageRoot();
    // The gate must hold the line in CI, never silently skip (a hosted
    // dependency layout differs from the monorepo git checkout). A missing
    // `zuraffa` root is a hard failure, not a skip.
    expect(
      zuraffaRoot,
      isNotNull,
      reason:
          'zuraffa package root not resolvable from package_config.json — '
          'the compiles-clean gate needs the resolved zuraffa dependency',
    );

    final temp = Directory.systemTemp.createTempSync('zcg_form_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_form_compiles\n'
      'environment:\n'
      '  sdk: ^3.11.0\n'
      'dependencies:\n'
      '  zuraffa:\n'
      '    path: ${zuraffaRoot!.path}\n',
    );

    final plugin = FormPlugin(spec: const FormSpec(entity: 'Product'));
    File(
      '${lib.path}/zfa_form_slice.dart',
    ).writeAsStringSync(plugin.emitFormSlice() + _entityStub);

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: temp.path,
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
    ], workingDirectory: temp.path);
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

/// Resolves the `zuraffa` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// A hosted `zuraffa` dependency resolves straight from its own
/// `package_config.json` entry. In the monorepo git checkout the generator
/// consumes, `zuraffa` is not a direct dependency — it is the parent of the
/// `zuraffa_core` checkout — so that layout is the fallback. When neither
/// resolves, the caller fails (never skips): the gate must hold in CI.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;

  String? rootUriFor(String name) {
    for (final entry in packages) {
      if (entry is Map && entry['name'] == name) {
        return entry['rootUri'] as String?;
      }
    }
    return null;
  }

  Directory? asDirectory(String? uri) {
    if (uri == null) return null;
    var path = uri;
    if (path.startsWith('file://')) {
      path = path.substring('file://'.length);
    }
    final dir = Directory(path);
    return dir.existsSync() ? dir : null;
  }

  // A hosted `zuraffa` dependency: its own package_config entry.
  final direct = asDirectory(rootUriFor('zuraffa'));
  if (direct != null && _isZuraffaPackage(direct)) return direct;

  // The monorepo git checkout: `zuraffa` is the parent of `zuraffa_core`. The
  // parent must actually BE the package — a hosted `zuraffa_core` has a parent
  // too (the pub cache directory), which exists but is no package at all, and
  // a `path:` dependency on it fails `dart pub get` with a confusing
  // "No pubspec.yaml found for package zuraffa".
  final coreRoot = asDirectory(rootUriFor('zuraffa_core'));
  if (coreRoot != null && _isZuraffaPackage(coreRoot.parent)) {
    return coreRoot.parent;
  }
  return null;
}

/// Whether [dir] is the `zuraffa` package itself — a `pubspec.yaml` declaring
/// `name: zuraffa`. Existence of the directory is not enough.
bool _isZuraffaPackage(Directory dir) {
  final pubspec = File('${dir.path}/pubspec.yaml');
  if (!pubspec.existsSync()) return false;
  return pubspec.readAsStringSync().contains(
    RegExp(r'^name:\s*zuraffa\s*$', multiLine: true),
  );
}
