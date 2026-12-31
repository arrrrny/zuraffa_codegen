import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/upcaster_emitter.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// Compiles-clean gate for the migration upcaster emitter (AGENTS.md rule 15 /
/// rule 4, this issue's `migrate` row).
///
/// The per-plugin suite asserts what the emitter *says*. This gate runs the
/// real `buildUpcasterLibrary` for a two-hop range (v1 → v3: two
/// `_productV<n>ToV<n+1>` steps plus the `migrateProduct` runner) and writes
/// the emitted library into a throwaway app, then runs
/// `dart analyze --fatal-infos`.
///
/// The upcaster is pure Dart — it transforms `Map<String, Object?>` wire maps
/// and stamps `schemaVersion`, with no zuraffa import — so the throwaway app
/// deliberately carries no facade dependency: the gate proves the emitted
/// chain compiles as the standalone Dart it is, and the analyzer's `--fatal-infos`
/// catches a broken step or runner signature rather than a substring.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zcg_migrate_clean_'));
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the emitted upcaster chain compiles as standalone Dart', () async {
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_migrate_compiles\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n',
    );

    final library = buildUpcasterLibrary(
      entity: 'Product',
      fromVersion: 1,
      toVersion: 3,
    );
    File('${app.path}/lib/product_upcaster.dart')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(CodeBuilderFactory.emit(library));

    final environment = <String, String>{
      if (Platform.environment['PUB_CACHE'] case final String cache)
        if (cache.isNotEmpty) 'PUB_CACHE': cache,
    };
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: environment,
    );
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed in ${app.path}\n${get.stderr}',
    );
    final analyze = Process.runSync(
      Platform.resolvedExecutable,
      ['analyze', '--fatal-infos'],
      workingDirectory: app.path,
      environment: environment,
    );
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted upcaster chain does not compile:\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );
  });
}
