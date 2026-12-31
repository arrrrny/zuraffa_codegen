import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/make/type_library_resolver.dart';

/// The type resolver turns the bare names a make spec carries into the import
/// each one needs, through the analyzer against the consumer package
/// (zuraffa_codegen#349). These pin the four verdicts a name can reach:
/// resolved, unresolved, ambiguous, and shared-library dedup.
void main() {
  late Directory consumer;

  setUp(() {
    consumer = Directory.systemTemp.createTempSync('zfa_type_resolver_');
    _write(consumer, 'pubspec.yaml', 'name: shop_app\n');
    // The root package entry is what maps lib/ files onto package: URIs.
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

  test('resolves a declared type to the library that declares it', () async {
    _write(
      consumer,
      'lib/src/domain/intents/refresh_listing_intent.dart',
      'final class RefreshListingIntent {}\n',
    );

    final resolution = await resolve(['RefreshListingIntent']);

    expect(resolution.imports, {
      'RefreshListingIntent':
          'package:shop_app/src/domain/intents/refresh_listing_intent.dart',
    });
    expect(resolution.unresolved, isEmpty);
    expect(resolution.ambiguous, isEmpty);
    expect(resolution.importUris, [
      'package:shop_app/src/domain/intents/refresh_listing_intent.dart',
    ]);
  });

  test('reports a name no library declares as unresolved', () async {
    _write(
      consumer,
      'lib/src/domain/models/known.dart',
      'final class Known {}\n',
    );

    final resolution = await resolve(['Known', 'Missing']);

    expect(resolution.imports.keys, ['Known']);
    expect(resolution.unresolved, ['Missing']);
    expect(resolution.ambiguous, isEmpty);
  });

  test('a dart:core name is never requested, so nothing is scanned', () async {
    // `String`, `List` and `DateTime` are visible without an import: no
    // library declares them and none ever needs to, so they must not reach
    // the resolution request (zuraffa_codegen#499 review).
    final resolution = await resolve(['String', 'List', 'DateTime', 'Future']);

    expect(resolution.imports, isEmpty);
    expect(resolution.unresolved, isEmpty);
    expect(resolution.ambiguous, isEmpty);
  });

  test('SDK primitives are never requested, so nothing is scanned', () async {
    // `bool`, `int`, `double` and `num` are declared by dart:core and visible
    // without an import, exactly like `String`: the durable wire codec encodes
    // them, so a use-case outputType may name one (zuraffa_codegen#505).
    final resolution = await resolve([
      'bool',
      'String',
      'int',
      'double',
      'num',
    ]);

    expect(resolution.imports, isEmpty);
    expect(resolution.unresolved, isEmpty);
    expect(resolution.ambiguous, isEmpty);
  });

  test('reports a name two libraries declare as ambiguous', () async {
    _write(consumer, 'lib/src/a/product.dart', 'final class Product {}\n');
    _write(consumer, 'lib/src/b/product.dart', 'final class Product {}\n');

    final resolution = await resolve(['Product']);

    expect(resolution.imports, isEmpty);
    expect(resolution.unresolved, isEmpty);
    expect(resolution.ambiguous['Product'], [
      'package:shop_app/src/a/product.dart',
      'package:shop_app/src/b/product.dart',
    ]);
  });

  test('two types from one library share exactly one import', () async {
    _write(
      consumer,
      'lib/src/domain/models/documents.dart',
      'final class FetchedDocument {}\n'
          'final class ParsedDocument {}\n',
    );

    final resolution = await resolve(['FetchedDocument', 'ParsedDocument']);

    expect(resolution.imports.keys, ['FetchedDocument', 'ParsedDocument']);
    expect(resolution.importUris, [
      'package:shop_app/src/domain/models/documents.dart',
    ]);
  });

  test('a type declared in a part resolves to the owning library', () async {
    _write(
      consumer,
      'lib/src/domain/models/documents.dart',
      "part 'documents.zorphy.dart';\n"
          'final class Documents {}\n',
    );
    _write(
      consumer,
      'lib/src/domain/models/documents.zorphy.dart',
      'part of \'documents.dart\';\n'
          'final class FetchedDocument {}\n',
    );

    final resolution = await resolve(['FetchedDocument']);

    expect(resolution.imports, {
      'FetchedDocument': 'package:shop_app/src/domain/models/documents.dart',
    });
  });

  test(
    'a candidate excluded by analysis_options is unresolved, not a crash',
    () async {
      _write(
        consumer,
        'analysis_options.yaml',
        'analyzer:\n'
            '  exclude:\n'
            '    - "**/models/**"\n',
      );
      _write(
        consumer,
        'lib/src/domain/models/pool_task.dart',
        "part 'pool_task.zorphy.dart';\n"
            'final class PoolTaskLibrary {}\n',
      );
      _write(
        consumer,
        'lib/src/domain/models/pool_task.zorphy.dart',
        "part of 'pool_task.dart';\n"
            'final class PoolTask {}\n',
      );

      final resolution = await resolve(['PoolTask']);

      expect(resolution.imports, isEmpty);
      expect(resolution.unresolved, ['PoolTask']);
      expect(resolution.ambiguous, isEmpty);
    },
  );

  test('a type declared in a part excluded from analysis still resolves to '
      'its owning library', () async {
    // Generated parts are routinely excluded from analysis
    // (`**/*.zorphy.dart`), and a part is not a library: the analyzer then
    // has no context for the part itself, but its owning library still
    // resolves it as a fragment. The part belongs to that library
    // (zuraffa_codegen#750).
    _write(
      consumer,
      'analysis_options.yaml',
      'analyzer:\n'
          '  exclude:\n'
          '    - "**/*.zorphy.dart"\n',
    );
    _write(
      consumer,
      'lib/src/domain/models/pool_task.dart',
      "part 'pool_task.zorphy.dart';\n"
          'abstract class \$PoolTask {}\n',
    );
    _write(
      consumer,
      'lib/src/domain/models/pool_task.zorphy.dart',
      "part of 'pool_task.dart';\n"
          'final class PoolTask {}\n'
          'final class UpdatePoolTask {}\n',
    );

    final resolution = await resolve(['PoolTask', 'UpdatePoolTask']);

    expect(resolution.imports, {
      'PoolTask': 'package:shop_app/src/domain/models/pool_task.dart',
      'UpdatePoolTask': 'package:shop_app/src/domain/models/pool_task.dart',
    });
    expect(resolution.unresolved, isEmpty);
    expect(resolution.ambiguous, isEmpty);
  });

  test('a part of a package-URI library resolves to that library', () async {
    _write(
      consumer,
      'analysis_options.yaml',
      'analyzer:\n  exclude:\n'
          '    - "**/*.zorphy.dart"\n',
    );
    _write(
      consumer,
      'lib/src/domain/models/pool_task.dart',
      "part 'pool_task.zorphy.dart';\n"
          'abstract class \$PoolTask {}\n',
    );
    _write(
      consumer,
      'lib/src/domain/models/pool_task.zorphy.dart',
      "part of 'package:shop_app/src/domain/models/pool_task.dart';\n"
          'final class PoolTask {}\n',
    );

    final resolution = await resolve(['PoolTask']);

    expect(resolution.imports, {
      'PoolTask': 'package:shop_app/src/domain/models/pool_task.dart',
    });
    expect(resolution.unresolved, isEmpty);
  });

  test('resolves a type declared by a local dependency package', () async {
    // The entity lives in a path dependency, so its owning library is the
    // dependency's, and the import must be that package's URI
    // (zuraffa_codegen#944).
    final dependency = Directory.systemTemp.createTempSync(
      'zfa_type_resolver_dep_',
    );
    addTearDown(() => dependency.deleteSync(recursive: true));
    _write(
      dependency,
      'lib/src/domain/entities/store_product/store_product.dart',
      'final class StoreProduct {}\n',
    );
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'commerce',
            'rootUri': p.toUri(dependency.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final resolution = await resolve(['StoreProduct']);

    expect(resolution.imports, {
      'StoreProduct': 'package:commerce/src/domain/entities/store_product/store_product.dart',
    });
    expect(resolution.unresolved, isEmpty);
    expect(resolution.ambiguous, isEmpty);
  });

  test('a type declared in a part of a dependency resolves there', () async {
    final dependency = Directory.systemTemp.createTempSync(
      'zfa_type_resolver_dep_part_',
    );
    addTearDown(() => dependency.deleteSync(recursive: true));
    _write(
      dependency,
      'lib/src/domain/entities/store_product/store_product.dart',
      "part 'store_product.zorphy.dart';\n"
          'abstract class \$StoreProduct {}\n',
    );
    _write(
      dependency,
      'lib/src/domain/entities/store_product/store_product.zorphy.dart',
      "part of 'store_product.dart';\n"
          'final class StoreProduct {}\n',
    );
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'commerce',
            'rootUri': p.toUri(dependency.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final resolution = await resolve(['StoreProduct']);

    expect(resolution.imports, {
      'StoreProduct': 'package:commerce/src/domain/entities/store_product/store_product.dart',
    });
  });

  test(
    'a name two dependency packages declare is ambiguous with both',
    () async {
      final first = Directory.systemTemp.createTempSync('zfa_type_resolver_a_');
      final second = Directory.systemTemp.createTempSync(
        'zfa_type_resolver_b_',
      );
      addTearDown(() => first.deleteSync(recursive: true));
      addTearDown(() => second.deleteSync(recursive: true));
      _write(first, 'lib/product.dart', 'final class Product {}\n');
      _write(second, 'lib/product.dart', 'final class Product {}\n');
      _write(
        consumer,
        '.dart_tool/package_config.json',
        const JsonEncoder.withIndent('  ').convert({
          'configVersion': 2,
          'packages': [
            {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
            {
              'name': 'commerce_a',
              'rootUri': p.toUri(first.path).toString(),
              'packageUri': 'lib/',
            },
            {
              'name': 'commerce_b',
              'rootUri': p.toUri(second.path).toString(),
              'packageUri': 'lib/',
            },
          ],
        }),
      );

      final resolution = await resolve(['Product']);

      expect(resolution.imports, isEmpty);
      expect(resolution.ambiguous['Product'], [
        'package:commerce_a/product.dart',
        'package:commerce_b/product.dart',
      ]);
    },
  );

  test('the app package wins over a dependency declaring the same name', () async {
    // A name the app's own package declares never reaches the dependency scan:
    // the app's declaration is the one its generated code must import, and
    // searching the graph anyway would turn every kernel name the app shadows
    // into an ambiguity error (zuraffa_codegen#944).
    final dependency = Directory.systemTemp.createTempSync(
      'zfa_type_resolver_shadow_',
    );
    addTearDown(() => dependency.deleteSync(recursive: true));
    _write(dependency, 'lib/product.dart', 'final class Product {}\n');
    _write(consumer, 'lib/src/product.dart', 'final class Product {}\n');
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'commerce',
            'rootUri': p.toUri(dependency.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final resolution = await resolve(['Product']);

    expect(resolution.imports, {
      'Product': 'package:shop_app/src/product.dart',
    });
    expect(resolution.ambiguous, isEmpty);
  });

  test('a package rooted in the pub cache is not searched', () async {
    // The pub cache is the toolchain's installed surface, not app code: an
    // entry under it must not resolve a name (it would turn a kernel name into
    // a false ambiguity). The probe lives in the same cache root the resolver
    // reads, so the exclusion is what keeps it out (zuraffa_codegen#944).
    final home = Platform.environment['HOME'];
    final configured = Platform.environment['PUB_CACHE'];
    final cache = configured != null && configured.isNotEmpty
        ? p.normalize(p.absolute(configured))
        : home == null || home.isEmpty
        ? null
        : p.normalize(p.absolute(p.join(home, '.pub-cache')));
    if (cache == null) return;
    final probe = Directory(
      p.join(
        cache,
        'zfa_resolver_probe_${pid}_${DateTime.now().microsecondsSinceEpoch}',
      ),
    )..createSync(recursive: true);
    addTearDown(() {
      if (probe.existsSync()) probe.deleteSync(recursive: true);
    });
    _write(probe, 'lib/product.dart', 'final class Product {}\n');
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'cached',
            'rootUri': p.toUri(probe.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final resolution = await resolve(['Product']);

    expect(resolution.imports, isEmpty);
    expect(resolution.ambiguous, isEmpty);
    expect(resolution.unresolved, ['Product']);
  });

  test('a project whose root package cannot be named fails closed', () async {
    final bare = Directory.systemTemp.createTempSync('zfa_type_resolver_bare_');
    addTearDown(() => bare.deleteSync(recursive: true));
    _write(bare, 'lib/src/thing.dart', 'final class Thing {}\n');

    await expectLater(
      TypeLibraryResolver(root: bare.path).resolve(['Thing']),
      throwsA(
        isA<ZfaMisuseError>().having(
          (error) => error.fixHint,
          'fixHint',
          contains('pubspec.yaml'),
        ),
      ),
    );
  });

  test(
    'decomposes a parameterized type and resolves the inner identifier',
    () async {
      // A spec names `List<ProfileRecord>`, not `ProfileRecord`: the resolver
      // must decompose the parameterized expression before requesting it
      // (zuraffa_codegen#2026).
      _write(
        consumer,
        'lib/src/domain/models/profile_record.dart',
        'final class ProfileRecord {}\n',
      );

      final resolution = await resolve(['List<ProfileRecord>']);

      expect(resolution.imports, {
        'ProfileRecord':
            'package:shop_app/src/domain/models/profile_record.dart',
      });
      expect(resolution.unresolved, isEmpty);
      expect(resolution.ambiguous, isEmpty);
    },
  );

  test(
    'decomposes a nullable type and resolves the inner identifier',
    () async {
      _write(
        consumer,
        'lib/src/web/web_view_handle.dart',
        'final class WebViewHandle {}\n',
      );

      final resolution = await resolve(['WebViewHandle?']);

      expect(resolution.imports, {
        'WebViewHandle': 'package:shop_app/src/web/web_view_handle.dart',
      });
      expect(resolution.unresolved, isEmpty);
      expect(resolution.ambiguous, isEmpty);
    },
  );

  test('decomposes a map type and resolves the value identifier, skipping '
      'core names', () async {
    _write(consumer, 'lib/src/cookie/cookie.dart', 'final class Cookie {}\n');

    final resolution = await resolve(['Map<String, Cookie>']);

    expect(resolution.imports, {
      'Cookie': 'package:shop_app/src/cookie/cookie.dart',
    });
    expect(resolution.unresolved, isEmpty);
    expect(resolution.ambiguous, isEmpty);
    // `Map` and `String` are dart:core names: they must not be requested
    // and so must not appear in the imports.
    expect(resolution.imports.keys, isNot(contains('Map')));
    expect(resolution.imports.keys, isNot(contains('String')));
  });

  test('resolves a type declared by a direct hosted dependency', () async {
    // A hosted dependency lives under the pub cache, which the resolver's
    // local graph walk skips by design (zuraffa_codegen#944); a type a direct
    // dependency exports must still resolve to that package's URI when it
    // names one (zuraffa_codegen#2026).
    final home = Platform.environment['HOME'];
    final configured = Platform.environment['PUB_CACHE'];
    final cache = configured != null && configured.isNotEmpty
        ? p.normalize(p.absolute(configured))
        : home == null || home.isEmpty
        ? null
        : p.normalize(p.absolute(p.join(home, '.pub-cache')));
    if (cache == null) return;
    final hosted = Directory(
      p.join(
        cache,
        'zfa_resolver_hosted_${pid}_${DateTime.now().microsecondsSinceEpoch}',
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
    expect(resolution.ambiguous, isEmpty);
  });

  test('a nonexistent type remains unresolved, including inside a '
      'parameterized type', () async {
    // Decomposition must not invent resolution: a name no library declares
    // is still reported, however the spec wrapped it.
    final resolution = await resolve(['NoSuchType', 'List<NoSuchType>']);

    expect(resolution.imports, isEmpty);
    expect(resolution.unresolved, ['NoSuchType']);
    expect(resolution.ambiguous, isEmpty);
  });
}

void _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}
