/// `MockPlugin` — deterministic mock data sources and mock providers.
///
/// For every [EntityDescriptor] it plans a
/// `data/datasources/mock_<entity>_data_source.dart` whose
/// `Mock<Entity>DataSource` holds an `InMemoryZfaStore<Entity>` over the
/// consumer's `ZfaStore` (constructed from `<Entity>.descriptor`) and
/// delegates `seed`/`read`/`upsert`/`query({ZorphyFilter<Entity>? where})` /
/// `watch({ZorphyFilter<Entity>? where})` to it, seeded from the generated
/// `<Entity>MockData.single` — no standalone entity map, no `mockito`,
/// no backend seam.
///
/// For every configured capability it plans a
/// `data/providers/mock_<capability>_provider.dart` whose
/// `Mock<Capability>Provider` implements `<Capability>Service` with scripted
/// responses selected by a [MockScenarioPolicy], [ZfaVirtualClock] latency
/// simulation and deterministic [AppFailure] injection. Emission is 100%
/// `package:code_builder`, zero `*Impl` suffix.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/naming.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_script_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_fake_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

/// The v8 mock emitter.
final class MockPlugin extends ZuraffaCodegenPlugin {
  /// Creates a mock plugin for [entities] and optional [capabilities].
  MockPlugin({
    required this.entities,
    this.capabilities = const [],
    this.ports = const [],
  });

  /// The entities to emit `Mock<Entity>DataSource` for.
  final List<EntityDescriptor> entities;

  /// The clean capability names to emit `Mock<Capability>Provider` for.
  final List<String> capabilities;

  /// The capability ports to emit a scripted `Fake<Port>` for.
  final List<PortSpec> ports;

  @override
  String get id => 'mock';

  @override
  String get name => 'v8 mock emitter';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // Every step of a run is planned before the single transaction commits,
    // so the shared driver must be planned once per RUN, not once per step:
    // two `mock:<Port>` steps would otherwise stage the same path twice and
    // the transaction rejects the batch as a duplicate operation.
    final driver = ports.isEmpty ? null : _driverOperation(context);
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path:
              'lib/src/data/datasources/mock_${entity.snakeName}_data_source.dart',
          spec: _mockDataSource(entity),
        ),
      for (final capability in capabilities)
        generatedFile(
          path:
              'lib/src/data/providers/mock_${snakeCase(capability)}_provider.dart',
          spec: _mockProvider(capability),
        ),
      ?driver,
    ];
    final diagnostics = <String>[];
    for (final port in ports) {
      final emitter = FakePortEmitter(port: port);
      diagnostics.addAll(emitter.diagnostics);
      operations.add(
        generatedFile(path: emitter.fakePath, spec: emitter.fakeLibrary()),
      );
    }
    return GenerationPlan(operations: operations, diagnostics: diagnostics);
  }

  /// The shared driver artifact: a create the first time, an update after, so
  /// a second `mock:<Port>` step in another run repairs the file instead of
  /// conflicting with it.
  ///
  /// Returns `null` when an earlier step of this same run already planned it.
  FileOperation? _driverOperation(GenerationContext context) {
    const path = MockScriptEmitter.path;
    final planned =
        context.store.getOrNull<Set<String>>(plannedOutputPathsKey) ??
        const <String>{};
    if (planned.contains(path)) return null;
    final content =
        '$generatedFileHeader\n\n'
        '${CodeBuilderFactory.emit(MockScriptEmitter.driverLibrary())}';
    final files = context.fileSystem;
    if (files.existsSync(path)) {
      return FileOperation.update(
        path: path,
        content: content,
        previousContent: files.readSync(path),
      );
    }
    return FileOperation.create(path: path, content: content);
  }

  Library _mockDataSource(EntityDescriptor entity) {
    // The data source holds the real in-memory adapter over the consumer's
    // ZfaStore and seeds it from the generated `<Entity>MockData.single`
    // tear-off. Every operation delegates to the adapter's failure-carrying
    // surface (read/upsert/query/watch) — no standalone entity map, no
    // backend seam, no mockito, and no nonexistent `ZfaBackend`/`get`.
    final dataSource = finalClass(
      name: entity.mockDataSourceName,
      fields: [
        finalField(
          name: '_dataSource',
          type: _generic('InMemoryZfaStore', [refer(entity.name)]),
        ),
      ],
      constructors: [
        Constructor((c) {
          c.requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'store'
                ..type = core('ZfaStore'),
            ),
          );
          c.initializers.add(
            Code(
              '_dataSource = InMemoryZfaStore<${entity.name}>('
              'store: store, descriptor: ${entity.name}.descriptor)',
            ),
          );
        }),
      ],
      methods: [
        method(
          name: 'seed',
          returns: _generic('Future', [
            _generic('Result', [
              _generic('List', [refer(entity.name)]),
              core('AppFailure'),
            ]),
          ]),
          body: 'return _dataSource.seedMocks(${entity.mockDataName}.single);',
        ),
        method(
          name: 'read',
          returns: _generic('Future', [
            _generic('Result', [_nullable(entity.name), core('AppFailure')]),
          ]),
          parameters: [
            Parameter(
              (b) => b
                ..name = 'key'
                ..type = refer('Object'),
            ),
          ],
          body: 'return _dataSource.read(key);',
        ),
        method(
          name: 'upsert',
          returns: _generic('Future', [
            _generic('Result', [refer(entity.name), core('AppFailure')]),
          ]),
          parameters: [
            Parameter(
              (b) => b
                ..name = 'value'
                ..type = refer(entity.name),
            ),
          ],
          body: 'return _dataSource.upsert(value);',
        ),
        Method((b) {
          b.name = 'query';
          b.returns = _generic('ZfaQuery', [refer(entity.name)]);
          b.optionalParameters.add(
            Parameter(
              (p) => p
                ..name = 'where'
                ..type = _nullableGeneric('ZorphyFilter', [refer(entity.name)])
                ..named = true,
            ),
          );
          b.body = Code('return _dataSource.query(where: where);');
        }),
        Method((b) {
          b.name = 'watch';
          b.returns = _generic('Stream', [
            _generic('List', [refer(entity.name)]),
          ]);
          b.optionalParameters.add(
            Parameter(
              (p) => p
                ..name = 'where'
                ..type = _nullableGeneric('ZorphyFilter', [refer(entity.name)])
                ..named = true,
            ),
          );
          b.body = Code('return _dataSource.watch(where: where);');
        }),
      ],
    );

    return Library((b) {
      b.directives.add(Directive.import('dart:async'));
      b.directives.add(
        Directive.import('package:zuraffa_core/zuraffa_core.dart'),
      );
      b.directives.add(
        Directive.import(
          '../../domain/entities/${entity.snakeName}/${entity.snakeName}.dart',
        ),
      );
      b.body.add(dataSource);
    });
  }

  Library _mockProvider(String capability) {
    final service = '${capability}Service';
    final latencyMethod = method(
      name: 'simulateLatency',
      returns: refer('Future<void>'),
      body: 'return _clock.sleep(_latency);',
    );

    final failMethod = method(
      name: 'failWith',
      returns: refer('AppFailure'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'error'
            ..type = refer('Object'),
        ),
      ],
      body: 'return AppFailure.from(error);',
    );

    // `asService` is an instance member that returns `this` typed as the
    // capability service contract the provider implements — never a top-level
    // function (a library-level `return this;` does not compile).
    final asServiceMethod = method(
      name: 'asService',
      returns: refer(service),
      body: 'return this;',
    );

    // The scripted outcome of one call: the selected [MockScenarioPolicy]
    // decides nominal, empty or typed-failure results. A done [ZfaContext] is
    // returned as its typed failure, never thrown, so the method honors the
    // `Result<T, AppFailure>` port contract.
    final respondMethod = Method((b) {
      b.name = 'respond';
      b.types.add(refer('T'));
      b.returns = refer('Future<Result<T, AppFailure>>');
      b.modifier = MethodModifier.async;
      // Named parameters live in `optionalParameters`; `required` is what
      // renders them inside `{...}` as `required`.
      b.optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'happyPath'
            ..type = refer('T')
            ..named = true
            ..required = true,
        ),
        Parameter(
          (p) => p
            ..name = 'empty'
            ..type = refer('T')
            ..named = true
            ..required = true,
        ),
        Parameter(
          (p) => p
            ..name = 'context'
            ..type = refer('ZfaContext')
            ..named = true
            ..required = true,
        ),
      ]);
      b.body = Code(r'''
final abort = context.abortFailure;
if (abort != null) {
  return Result<T, AppFailure>.err(abort);
}
await simulateLatency();
return switch (policy) {
  MockScenarioPolicy.happyPath => Result<T, AppFailure>.ok(happyPath),
  MockScenarioPolicy.empty => Result<T, AppFailure>.ok(empty),
  MockScenarioPolicy.failure => Result<T, AppFailure>.err(
    AppFailure.unexpected(message: 'scripted mock failure'),
  ),
  MockScenarioPolicy.timeout => Result<T, AppFailure>.err(
    AppFailure.timeout(message: 'scripted mock timeout'),
  ),
  MockScenarioPolicy.cancelled => Result<T, AppFailure>.err(
    AppFailure.cancelled(message: 'scripted mock cancellation'),
  ),
};''');
    });

    return Library((b) {
      // The mock speaks the kernel's runtime vocabulary unprefixed and its
      // testing surface (`MockScenarioPolicy`, `VirtualClock`) directly.
      b.directives.add(Directive.import(SpecUrls.zuraffa));
      b.directives.add(Directive.import(SpecUrls.zuraffaCoreTesting));
      // The app's `<Capability>Service` contract the provider implements —
      // without this import the `implements` names an unresolvable type
      // (zuraffa_codegen#2206). Emitted from the provider's directory, the
      // service lives at `../../domain/services/<snake>_service.dart`.
      b.directives.add(
        Directive.import(
          '../../domain/services/${snakeCase(capability)}_service.dart',
        ),
      );
      b.body.add(
        finalClass(
          name: 'Mock${capability}Provider',
          fields: [
            finalField(name: '_clock', type: refer('ZfaVirtualClock')),
            finalField(name: '_latency', type: refer('Duration')),
            finalField(name: 'policy', type: refer('MockScenarioPolicy')),
          ],
          methods: [latencyMethod, failMethod, asServiceMethod, respondMethod],
          implements: [refer(service)],
          constructors: [
            Constructor((c) {
              c.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = '_clock'
                    ..toThis = true,
                ),
              );
              c.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = '_latency'
                    ..toThis = true,
                ),
              );
              c.optionalParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'policy'
                    ..named = true
                    ..toThis = true
                    ..defaultTo = const Code('MockScenarioPolicy.happyPath'),
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}

/// `Symbol<A, B>` as a structured type reference — the emitter's generic
/// seam (mirrors `MockScriptEmitter._generic`).
TypeReference _generic(String symbol, List<Reference> types) => TypeReference(
  (b) => b
    ..symbol = symbol
    ..types.addAll(types),
);

/// `Symbol?` as a structured nullable type reference.
TypeReference _nullable(String symbol) => TypeReference(
  (b) => b
    ..symbol = symbol
    ..isNullable = true,
);

/// `List<Symbol>?` as a structured nullable generic type reference — the
/// optional `where` filter the adapter's query/watch take.
TypeReference _nullableGeneric(String symbol, List<Reference> types) =>
    TypeReference(
      (b) => b
        ..symbol = symbol
        ..types.addAll(types)
        ..isNullable = true,
    );
