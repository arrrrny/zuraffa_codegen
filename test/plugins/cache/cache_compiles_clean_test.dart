import 'dart:io';

import 'package:test/test.dart';

import '../../core/builder/factories/locked_zorphy_annotation.dart';

import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/plugins/cache/cache_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the cache-policy emitter (AGENTS.md rule 15 /
/// rule 4, this issue's `cache` row).
///
/// The per-plugin suite asserts what the emitter *says* — the emitted
/// `<Entity>CachePolicy` text. That is syntax, never semantics: a gate that
/// resolves the **real** `zuraffa` facade and `zuraffa_core` and runs
/// `dart analyze --fatal-infos` over the emitted bytes is what proves the
/// `CachePolicy.staleWhileRevalidate` / `CachePolicy.networkFirst` calls and
/// the policy return type resolve against the kernel this generator targets.
///
/// The entity is a real descriptor (the same `Product` the repository gate
/// uses, `id/name/price`), so the plugin emits for a genuine descriptor rather
/// than a stub, and the emitted file is the plugin's real output, copied
/// verbatim into the throwaway app. No stub is appended: a missing import or a
/// wrong signature fails here, not as a substring nobody checked.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zcg_cache_clean_'));
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the emitted cache policy compiles against the real zuraffa line', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      fail(
        'zuraffa_core package root not resolvable from package_config.json '
        '— the compiles-clean gate needs the resolved kernel dependency',
      );
    }

    final facade = emitFacade(workspace: temp, coreRoot: coreRoot);
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      '${facadeConsumerPubspec(name: 'zcg_cache_compiles', emitted: facade, coreRoot: coreRoot, extraDependencies: {'zorphy_annotation': lockedZorphyAnnotation()})}\n'
      'dev_dependencies:\n'
      '  lints: any\n',
    );
    File('${app.path}/analysis_options.yaml').writeAsStringSync(
      'linter:\n'
      '  rules:\n'
      '    - prefer_initializing_formals\n',
    );

    final plan = await CachePlugin(entities: [_product()])
        .plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));
    final operation = plan.operations.singleWhere(
      (o) => o.path.endsWith('product_cache_policy.dart'),
    );
    final emitted = File('${app.path}/${operation.path}')
      ..parent.createSync(recursive: true);
    emitted.writeAsStringSync(operation.content!);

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
          'the emitted cache policy does not compile against the real '
          'facade/kernel:\n${analyze.stdout}\n${analyze.stderr}',
    );
  });
}

/// The `Product` descriptor the repository gate uses (`id/name/price`), so the
/// cache plugin emits for a genuine, non-stub entity.
EntityDescriptor _product() => EntityDescriptor(
  name: 'Product',
  principalKey: 'id',
  fields: const [
    ResolvedField(name: 'id', valueType: 'String', pointer: '/id'),
    ResolvedField(name: 'name', valueType: 'String', pointer: '/name'),
    ResolvedField(name: 'price', valueType: 'int', pointer: '/price'),
  ],
);
