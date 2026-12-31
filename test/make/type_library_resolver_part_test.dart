import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/type_library_resolver.dart';

/// Pairing test for `type_library_resolver_part.dart` (AGENTS.md rule 11): the
/// part carries the resolver's private helper surface — identifier
/// decomposition, the direct-dependency walk, and the part-of owning-library
/// resolution — and is driven here through the public `TypeLibraryResolver`
/// entry point. These mirror the part's responsibilities that the main
/// resolver test does not all pin: nested generic decomposition, the
/// direct-only (transitive never scanned) rule, and the part-of chain.
void main() {
  late Directory consumer;

  setUp(() {
    consumer = Directory.systemTemp.createTempSync('zfa_type_resolver_part_');
    _write(consumer, 'pubspec.yaml', 'name: shop_app\n');
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {
            'name': 'shop_app',
            'rootUri': '../',
            'packageUri': 'lib/',
            'languageVersion': '3.9',
          },
        ],
      }),
    );
  });

  tearDown(() => consumer.deleteSync(recursive: true));

  Future<TypeImportResolution> resolve(List<String> names) =>
      TypeLibraryResolver(root: consumer.path).resolve(names);

  test(
    'decomposes a nested generic type and resolves the inner identifier',
    () async {
      // The part's tokeniser must reach an identifier nested two levels deep
      // (`Map<String, List<Cookie>>`), not only a single parametrization.
      _write(consumer, 'lib/src/cookie/cookie.dart', 'final class Cookie {}\n');

      final resolution = await resolve(['Map<String, List<Cookie>>']);

      expect(resolution.imports, {
        'Cookie': 'package:shop_app/src/cookie/cookie.dart',
      });
      expect(resolution.unresolved, isEmpty);
      expect(resolution.ambiguous, isEmpty);
      // `Map`, `String` and `List` are dart:core names: never requested.
      expect(resolution.imports.keys, isNot(contains('Map')));
      expect(resolution.imports.keys, isNot(contains('List')));
      expect(resolution.imports.keys, isNot(contains('String')));
    },
  );

  test('does not scan a transitive dependency (only direct dependencies are '
      'walked)', () async {
    // `_directDependencyLibraries` reads the pubspec.yaml dependency list, so
    // a package present in package_config.json but absent from pubspec.yaml
    // is transitive and must not be resolved (zuraffa_codegen#2026). The
    // package lives under the pub cache so the local graph walk also skips it
    // (#944), leaving it invisible to both walks — exactly a transitive dep.
    final cache = _pubCacheRoot();
    if (cache == null) return;
    final transitive = Directory(
      p.join(
        cache,
        'zfa_resolver_part_transitive_${pid}_${DateTime.now().microsecondsSinceEpoch}',
      ),
    )..createSync(recursive: true);
    addTearDown(() => transitive.deleteSync(recursive: true));
    _write(
      transitive,
      'lib/src/deep/only_transitive.dart',
      'final class OnlyTransitive {}\n',
    );
    _write(
      consumer,
      'pubspec.yaml',
      'name: shop_app\ndependencies:\n  shop_direct: ^1.0.0\n',
    );
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'shop_transitive',
            'rootUri': p.toUri(transitive.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final resolution = await resolve(['OnlyTransitive']);

    expect(resolution.imports, isEmpty);
    expect(resolution.unresolved, ['OnlyTransitive']);
    expect(resolution.ambiguous, isEmpty);
  });

  test('resolves a type declared by a direct hosted dependency', () async {
    // The part's hosted-dependency walk reaches a direct dependency under the
    // pub cache, which the local graph walk skips by design (#944).
    final cache = _pubCacheRoot();
    if (cache == null) return;
    final hosted = Directory(
      p.join(
        cache,
        'zfa_resolver_part_hosted_${pid}_${DateTime.now().microsecondsSinceEpoch}',
      ),
    )..createSync(recursive: true);
    addTearDown(() => hosted.deleteSync(recursive: true));
    _write(
      hosted,
      'lib/src/ports/markdown_conversion_port.dart',
      'abstract class MarkdownConversionPort {}\n',
    );
    _write(
      consumer,
      'pubspec.yaml',
      'name: shop_app\ndependencies:\n  shop_hosted: ^1.0.0\n',
    );
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'shop_hosted',
            'rootUri': p.toUri(hosted.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final resolution = await resolve(['MarkdownConversionPort']);

    expect(resolution.imports, {
      'MarkdownConversionPort':
          'package:shop_hosted/src/ports/markdown_conversion_port.dart',
    });
    expect(resolution.unresolved, isEmpty);
  });

  test('resolves a type declared in a part of a dependency through the '
      'owning library', () async {
    // The part's `_owningLibraryPath`/`_resolvePartUri`/`_partOfUri` chain:
    // a type declared in a part resolves to the owning library's URI, not the
    // part's.
    final cache = _pubCacheRoot();
    if (cache == null) return;
    final hosted = Directory(
      p.join(
        cache,
        'zfa_resolver_part_lib_${pid}_${DateTime.now().microsecondsSinceEpoch}',
      ),
    )..createSync(recursive: true);
    addTearDown(() => hosted.deleteSync(recursive: true));
    _write(
      hosted,
      'lib/src/parts/models.dart',
      "part 'data.dart';\n\nfinal class Models {}\n",
    );
    _write(
      hosted,
      'lib/src/parts/data.dart',
      "part of 'models.dart';\n\nfinal class SharedToken {}\n",
    );
    _write(
      consumer,
      'pubspec.yaml',
      'name: shop_app\ndependencies:\n  shop_hosted: ^1.0.0\n',
    );
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'shop_hosted',
            'rootUri': p.toUri(hosted.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final resolution = await resolve(['SharedToken']);

    expect(resolution.imports, {
      'SharedToken': 'package:shop_hosted/src/parts/models.dart',
    });
    expect(resolution.unresolved, isEmpty);
  });
}

String? _pubCacheRoot() {
  final configured = Platform.environment['PUB_CACHE'];
  if (configured != null && configured.isNotEmpty) {
    return p.normalize(p.absolute(configured));
  }
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) return null;
  return p.normalize(p.absolute(p.join(home, '.pub-cache')));
}

void _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}
