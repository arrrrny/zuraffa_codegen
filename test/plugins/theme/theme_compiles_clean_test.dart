import 'package:zuraffa_codegen/src/version.dart';

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/theme_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/theme/theme_plugin.dart';

/// Compiles-clean gate for the theme emitter (AGENTS.md rule 4 / issue #65).
///
/// The per-plugin suite asserts substrings and `parseString(...).errors.isEmpty`
/// — syntax, never semantics — so an emitted service that references an
/// undeclared member or a mistyped getter would still pass green. This gate
/// writes the emitted `zfa_theme_spec.dart` + `theme_service.dart` into a real
/// package and runs `dart analyze` over them.
///
/// The service imports its colocated spec relatively and references the concrete
/// `ZfaThemeSpec` that zorphy generates from the `$ZfaThemeSpec` root, so the
/// fixture appends a minimal concrete stub to the spec file — the one symbol the
/// generator expects a sibling generator to provide.
void main() {
  test('theme spec and service emit compilable Dart', () {
    final zuraffaRoot = _zuraffaPackageRoot();
    if (zuraffaRoot == null) {
      markTestSkipped(
        'zuraffa package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa dependency',
      );
      return;
    }

    final temp = Directory.systemTemp.createTempSync('zcg_theme_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_theme_compiles\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  zuraffa:\n'
      '    path: ${zuraffaRoot.path}\n',
    );

    final plugin = ThemePlugin(spec: _spec);
    File('${lib.path}/zfa_theme_spec.dart')
        .writeAsStringSync(plugin.emitThemeSpec());
    // The emitted spec declares `part 'zfa_theme_spec.zorphy.dart';`; the
    // fixture supplies the part zorphy would generate.
    File('${lib.path}/zfa_theme_spec.zorphy.dart')
        .writeAsStringSync(_concreteStub);
    File('${lib.path}/theme_service.dart')
        .writeAsStringSync(plugin.emitThemeService());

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

const _spec = ThemeSpec(
  tokens: [
    PatternField(name: 'primary', type: 'int'),
    PatternField(name: 'fontFamily', type: 'String'),
    PatternField(name: 'spacingSmall', type: 'double'),
  ],
);

/// The concrete `ZfaThemeSpec` zorphy generates from the `$ZfaThemeSpec` root.
/// The service references it by name, so the analyze fixture supplies the shape.
const _concreteStub = r'''
part of 'zfa_theme_spec.dart';

class ZfaThemeSpec {
  const ZfaThemeSpec(this.primary, this.fontFamily, this.spacingSmall);

  final int primary;

  final String fontFamily;

  final double spacingSmall;
}
''';

/// Resolves the `zuraffa` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// A hosted `zuraffa` dependency resolves straight from its own
/// `package_config.json` entry. In the monorepo git checkout the generator
/// consumes, `zuraffa` is not a direct dependency — it is the parent of the
/// `zuraffa_core` checkout — so that layout is the fallback. When neither
/// resolves, the caller decides: the gate must hold in CI, never silently skip.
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
