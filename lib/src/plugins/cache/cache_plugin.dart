/// `CachePlugin` — `CachePolicy` wrapper emission.
///
/// For every [EntityDescriptor] it plans a `<entity>_cache_policy.dart` whose
/// `<Entity>CachePolicy` wraps the kernel's closed `CachePolicy` union
/// (`noCache` / `cacheFirst` / `networkFirst` / `staleWhileRevalidate`) so a
/// repository can declare its freshness strategy per entity. Emission is
/// 100% `package:code_builder` and deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// The cache-policy wrapper emitter.
final class CachePlugin extends ZuraffaCodegenPlugin {
  /// Creates a cache plugin for [entities].
  CachePlugin({required this.entities});

  /// The entities to emit a cache policy for.
  final List<EntityDescriptor> entities;

  @override
  String get id => 'cache';

  @override
  String get name => 'v8 cache policy emitter';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path: 'lib/src/cache/${entity.snakeName}_cache_policy.dart',
          spec: _cachePolicy(entity),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _cachePolicy(EntityDescriptor entity) {
    final policyMethod = method(
      name: 'policy',
      returns: core('CachePolicy'),
      body:
          'return CachePolicy.staleWhileRevalidate('
          'maxAge: const Duration(minutes: 15));',
    );

    final offlineMethod = method(
      name: 'offlineFirst',
      returns: core('CachePolicy'),
      // No offlineFirst policy exists in the kernel union: networkFirst is its
      // offline-first semantics (load, then fall back to the cache on error).
      body: 'return CachePolicy.networkFirst(ttl: const Duration(days: 1));',
    );

    return Library((b) {
      b.body.add(
        finalClass(
          name: '${entity.name}CachePolicy',
          methods: [policyMethod, offlineMethod],
        ),
      );
    });
  }
}
