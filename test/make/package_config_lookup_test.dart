import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/package_config_lookup.dart';

/// The package metadata the resolver derives import URIs from, asserted
/// against a temp package instead of through a full analyzer run.
void main() {
  late Directory project;

  setUp(() {
    project = Directory.systemTemp.createTempSync('zfa_package_lookup_');
  });

  tearDown(() => project.deleteSync(recursive: true));

  void writeConfig(List<Map<String, Object?>> packages) {
    File(p.join(project.path, '.dart_tool', 'package_config.json'))
      ..createSync(recursive: true)
      ..writeAsStringSync(
        const JsonEncoder.withIndent('  ')
            .convert({'configVersion': 2, 'packages': packages}),
      );
  }

  test('packageName comes from the root package_config entry', () {
    writeConfig([
      {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
    ]);

    expect(
      PackageConfigLookup(projectRoot: project.path).packageName,
      'shop_app',
    );
  });

  test('packageName falls back to pubspec.yaml without a config', () {
    File(p.join(project.path, 'pubspec.yaml'))
        .writeAsStringSync('name: shop_app\n');

    expect(
      PackageConfigLookup(projectRoot: project.path).packageName,
      'shop_app',
    );
  });

  test('packageName is null when neither source names the package', () {
    expect(PackageConfigLookup(projectRoot: project.path).packageName, isNull);
  });

  test('resolveRootUri joins a relative URI against the config directory', () {
    expect(
      PackageConfigLookup.resolveRootUri('../', '/tmp/app/.dart_tool'),
      '/tmp/app',
    );
    expect(
      PackageConfigLookup.resolveRootUri(
        'file:///tmp/app',
        '/tmp/app/.dart_tool',
      ),
      '/tmp/app',
    );
    expect(
      PackageConfigLookup.resolveRootUri('/abs/app', '/tmp/app/.dart_tool'),
      '/abs/app',
    );
  });

  test('packageUriPath maps a package URI onto its file', () {
    writeConfig([
      {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
    ]);
    final lookup = PackageConfigLookup(projectRoot: project.path);

    expect(
      lookup.packageUriPath(Uri.parse('package:shop_app/src/a.dart')),
      p.normalize(p.join(project.path, 'lib', 'src', 'a.dart')),
    );
    expect(lookup.packageUriPath(Uri.parse('package:other/a.dart')), isNull);
    expect(lookup.packageUriPath(Uri.parse('package:')), isNull);
  });
}
