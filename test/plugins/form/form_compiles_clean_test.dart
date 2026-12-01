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
    if (zuraffaRoot == null) {
      markTestSkipped(
        'zuraffa package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa dependency',
      );
      return;
    }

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
      '    path: ${zuraffaRoot.path}\n',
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

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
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
/// `package_config.json` (the parent of the `zuraffa_core` git checkout), or
/// `null` when it cannot be found.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  String? coreRoot;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      coreRoot = entry['rootUri'] as String?;
      break;
    }
  }
  if (coreRoot == null) return null;
  var uri = coreRoot;
  if (uri.startsWith('file://')) {
    uri = uri.substring('file://'.length);
  }
  // zuraffa_core lives at <zuraffa-root>/zuraffa_core.
  final root = Directory(uri).parent;
  return root.existsSync() ? root : null;
}
