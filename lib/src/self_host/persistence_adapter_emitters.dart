/// The persistent adapter emitters: the adapter class, its descriptor getter,
/// the read members, `dispose` with its chain-release block, and the method
/// list (split out of `PersistenceFactory`).
///
/// The serialized write arms live in
/// `persistence_adapter_mutation_emitters.dart`, the query/stream members and
/// the `decode` pair in `persistence_adapter_stream_emitters.dart`, and the
/// atomic conditional write with the patch reconciliation in the
/// `persistence_adapter_cas_emitters.dart` part; this file keeps the
/// entrypoints `emitAdapter` calls, so the adapter surface is one import.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';
part 'persistence_adapter_cas_emitters.dart';

/// The shared durable adapter class every mechanism wrapper extends.
const String persistentAdapterClass = 'PersistentStoreDataSource';

/// The default bound `dispose` gives the in-flight mutation chain.
const String disposeTimeoutDefault = 'const Duration(seconds: 30)';

/// The mechanism whose shape the shared durable base emits: sqlite and
/// file_wal branch identically in every adapter emitter, so one representative
/// mechanism drives them.
const PersistenceMechanism _durableShape = PersistenceMechanism.fileWal;

extension PersistenceAdapterEmitters on PersistenceFactory {
  /// The typed adapter class name for [mechanism].
  String adapterClass(PersistenceMechanism mechanism) => switch (mechanism) {
    PersistenceMechanism.inMemory => 'InMemoryStoreDataSource',
    PersistenceMechanism.sqlite => 'SqliteStoreDataSource',
    PersistenceMechanism.fileWal => 'FileWalStoreDataSource',
  };

  /// Emits one `final class <Adapter>StoreDataSource<T extends ZorphyEntityBase<Object?>>`.
  ///
  /// The in-memory mechanism owns its whole implementation. A durable
  /// mechanism is a thin wrapper over [persistentAdapterClass] in
  /// `persistent_store_adapter.dart`: sqlite and file_wal differ only by the
  /// class name, so their shared body is emitted once (issue #1197).
  String emitAdapter(String coreVersion, PersistenceMechanism mechanism) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    final spec = Library((lib) {
      lib.directives.addAll([
        if (!persistent) Directive.import('dart:async'),
        if (!persistent) Directive.import(zuraffaCoreUrl),
        if (zorphyImportRequired(coreVersion))
          Directive.import(zorphyAnnotationUrl),
        if (persistent) Directive.import(persistentAdapterImport),
      ]);
      lib.body.add(
        Class((b) {
          final adapterName = adapterClass(mechanism);
          b
            ..name = adapterName
            ..modifier = ClassModifier.final$
            ..types.add(_entityType(coreVersion))
            ..docs.add(
              persistent
                  ? '/// Durable `$adapterName<T>` adapter (Layer 3 / ZCG-011): '
                        'the mechanism name over [PersistentStoreDataSource], '
                        'which owns the shared implementation.'
                  : '/// Persistent `$adapterName<T>` adapter (Layer 3 / ZCG-011).',
            )
            ..constructors.add(
              persistent
                  ? _wrapperConstructor()
                  : _adapterConstructor(mechanism, coreVersion),
            );
          if (persistent) {
            b.extend = refer('$persistentAdapterClass<T>');
          } else {
            b
              ..implements.add(refer('ZfaStoreAdapter<T>', zuraffaCoreUrl))
              ..fields.addAll(_adapterFields(mechanism, coreVersion))
              ..methods.addAll(adapterMethods(mechanism, coreVersion));
          }
        }),
      );
    });
    return '${header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  /// Emits the one shared durable adapter implementation.
  ///
  /// Every durable mechanism's member set is identical (the mechanism only
  /// names the wrapper class), so the base is emitted from the same emitters
  /// under one representative mechanism.
  String emitPersistentAdapterBase(String coreVersion) =>
      '${header(coreVersion)}\n\n'
      '${CodeBuilderFactory.emit(_adapterRootLibrary(coreVersion))}';

  /// The generic entity type parameter every adapter declares.
  ///
  /// Bounded `ZorphyEntityBase<Object?>`, exactly the bound
  /// `ZfaStoreAdapter<T>` declares: the raw `ZorphyEntityBase` reads as
  /// `ZorphyEntityBase<dynamic>` and is not strict-raw-type clean
  /// (zuraffa_codegen#1225).
  TypeReference _entityType(String coreVersion) => TypeReference(
    (t) => t
      ..symbol = 'T'
      ..bound = refer('ZorphyEntityBase<Object?>', zorphyUrlForKernel(coreVersion)),
  );

  /// The fields an adapter holds: the store port and the watch registry
  /// always, the durable chain only for a mechanism-backed adapter.
  List<Field> _adapterFields(PersistenceMechanism mechanism, String coreVersion) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return [
      Field(
        (f) => f
          ..name = '_store'
          ..modifier = FieldModifier.final$
          ..type = refer('ZfaStore', zuraffaCoreUrl),
      ),
      Field(
        (f) => f
          ..name = '_descriptor'
          ..modifier = FieldModifier.final$
          ..type = refer('ZorphyEntityDescriptor<T>', zorphyUrlForKernel(coreVersion)),
      ),
      if (persistent)
        Field(
          (f) => f
            ..name = '_rows'
            ..modifier = FieldModifier.final$
            ..type = refer('PersistentStoreRows', rowsImport),
        ),
      Field(
        (f) => f
          ..name = '_changes'
          ..modifier = FieldModifier.final$
          ..type = refer('StreamController<Object?>')
          ..assignment = Code(
            'StreamController<Object?>.broadcast(sync: true)',
          ),
      ),
      Field(
        (f) => f
          ..name = '_watches'
          ..modifier = FieldModifier.final$
          ..type = refer('Map<StreamController<List<T>>, void Function()?>')
          ..assignment = Code(
            '<StreamController<List<T>>, void Function()?>{}',
          ),
      ),
      if (persistent)
        Field(
          (f) => f
            ..name = '_mutations'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, Future<void>>')
            ..assignment = Code('<String, Future<void>>{}'),
        ),
      if (persistent)
        Field(
          (f) => f
            ..name = '_barrier'
            ..type = refer('Future<void>')
            ..assignment = Code('Future<void>.value()'),
        ),
      Field(
        (f) => f
          ..name = '_disposed'
          ..type = refer('bool')
          ..assignment = Code('false'),
      ),
      if (persistent)
        Field(
          (f) => f
            ..name = '_disposeTimeout'
            ..modifier = FieldModifier.final$
            ..type = refer('Duration'),
        ),
    ];
  }

  /// The constructor of an adapter: the store port and descriptor, plus the
  /// rows driver and the dispose bound on a mechanism-backed one.
  Constructor _adapterConstructor(PersistenceMechanism mechanism, String coreVersion) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return Constructor(
      (c) => c
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'store'
              ..type = refer('ZfaStore', zuraffaCoreUrl),
          ),
          Parameter(
            (p) => p
              ..name = 'descriptor'
              ..type = refer('ZorphyEntityDescriptor<T>', zorphyUrlForKernel(coreVersion)),
          ),
        ])
        ..optionalParameters.addAll([
          if (persistent)
            Parameter(
              (p) => p
                ..name = 'rows'
                ..named = true
                ..required = true
                ..type = refer('PersistentStoreRows', rowsImport),
            ),
          if (persistent)
            Parameter(
              (p) => p
                ..name = 'disposeTimeout'
                ..named = true
                ..type = refer('Duration')
                ..defaultTo = const Code(disposeTimeoutDefault),
            ),
        ])
        ..initializers.addAll([
          refer('_store').assign(refer('store')).code,
          refer('_descriptor').assign(refer('descriptor')).code,
          if (persistent) refer('_rows').assign(refer('rows')).code,
          if (persistent)
            refer('_disposeTimeout').assign(refer('disposeTimeout')).code,
        ]),
    );
  }

  /// The constructor of a durable wrapper: every parameter is a super formal
  /// forwarding to [persistentAdapterClass], so the wrapper declares nothing
  /// of its own and carries no forwarding initializer (issue #1281).
  Constructor _wrapperConstructor() => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'store'
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..toSuper = true,
        ),
      ])
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'rows'
            ..named = true
            ..required = true
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'disposeTimeout'
            ..named = true
            ..toSuper = true
            ..defaultTo = const Code(disposeTimeoutDefault),
        ),
      ]),
  );

  /// The adapter's member set for [mechanism]: the kernel port methods plus
  /// the persistence-only read/write members.
  List<Method> adapterMethods(PersistenceMechanism mechanism, String coreVersion) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return [
      descriptorGetter(coreVersion),
      readMethod(),
      readAllMethod(),
      decodeMethod(),
      upsertMethod(mechanism),
      patchMethod(mechanism, coreVersion),
      compareAndSetMethod(mechanism),
      deleteMethod(mechanism),
      batchMethod(mechanism),
      queryMethod(coreVersion),
      snapshotMethod(coreVersion),
      watchMethod(coreVersion),
      watchQueryMethod(mechanism),
      disposeMethod(mechanism),
      notifyMethod(),
      if (persistent) serializedMethod(),
      if (persistent) serializedAllMethod(),
      if (persistent) reconcileMethod(),
      loadMethod(mechanism),
      if (persistent) ...[
        decodeAllMethod(),
        persistMethod(mechanism),
        flushMethod(),
      ],
    ];
  }

  /// The public CRUD/watch members that stay on the root class
  /// (zuraffa_codegen#1866).
  List<Method> _adapterPublicMethods(
    PersistenceMechanism mechanism,
    String coreVersion,
  ) => [
    descriptorGetter(coreVersion),
    readMethod(),
    readAllMethod(),
    decodeMethod(),
    upsertMethod(mechanism),
    patchMethod(mechanism, coreVersion),
    compareAndSetMethod(mechanism),
    deleteMethod(mechanism),
    batchMethod(mechanism),
    watchMethod(coreVersion),
    watchQueryMethod(mechanism),
    disposeMethod(mechanism),
    loadMethod(mechanism),
  ];

  /// The private query/index/serialization helpers that move to the
  /// `store_internals.dart` part base (zuraffa_codegen#2598). The durable root
  /// extends that base; the helpers are methods on it beside the adapter
  /// fields, so they read the state directly (single-public-root shape).
  List<Method> _adapterPrivateHelpers(PersistenceMechanism mechanism) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return [
      notifyMethod(),
      if (persistent) serializedMethod(),
      if (persistent) serializedAllMethod(),
      if (persistent) reconcileMethod(),
      if (persistent) reconcileMirrorToDurableMethod(),
      if (persistent) ...[
        decodeAllMethod(),
        persistMethod(mechanism),
        flushMethod(),
      ],
    ];
  }

  /// The root constructor: a pure forwarding constructor. The adapter state
  /// and the helpers live in the private `_PersistentStoreState` base in the
  /// part, so the root declares no fields and forwards every argument with
  /// `toSuper` (zuraffa_codegen#2598 single-public-root shape). The super
  /// formals are deliberately untyped: a type on a super formal is redundant
  /// (the type comes from the superclass constructor) and fires the consumer's
  /// `type_init_formals` lint, which red the emitted zuara facade
  /// (zuraffa_codegen#1916).
  Constructor _adapterDelegatingConstructor() => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'store'
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..toSuper = true,
        ),
      ])
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'rows'
            ..named = true
            ..required = true
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'disposeTimeout'
            ..named = true
            ..defaultTo = const Code(disposeTimeoutDefault)
            ..toSuper = true,
        ),
      ]),
  );

  /// The root library of the split adapter (zuraffa_codegen#2598): the proof
  /// header, the imports every part shares, the `part` directive, and the
  /// single public abstract base class carrying the CRUD/watch surface and
  /// delegating to the private state/helpers base in
  /// `persistent_store_adapter/store_internals.dart`. One public class (no
  /// base + facade split); the private base holds the state and helpers so the
  /// root can `extend` it instead of mixing it in — a mixin would need
  /// `on PersistentStoreDataSource<T>`, which is the class itself and
  /// therefore recursive.
  Library _adapterRootLibrary(String coreVersion) => Library((lib) {
    lib.directives.addAll([
      Directive.import('dart:async'),
      Directive.import(rowsImport),
      Directive.import(zuraffaCoreUrl),
      if (zorphyImportRequired(coreVersion))
        Directive.import(zorphyAnnotationUrl),
      Directive.part('persistent_store_adapter/store_internals.dart'),
    ]);
    lib.body.add(
      Class((b) {
        b
          ..name = persistentAdapterClass
          ..modifier = ClassModifier.base
          ..abstract = true
          ..types.add(_entityType(coreVersion))
          ..docs.add(
            '/// The shared durable `ZfaStoreAdapter<T>` implementation: the\n'
            '/// rows-backed write path, its per-key mutation chain and the\n'
            '/// reactive watch registry.\n'
            '///\n'
            '/// `SqliteStoreDataSource` and `FileWalStoreDataSource` extend it\n'
            '/// and only name their mechanism, so a fix lands here once instead\n'
            '/// of drifting between two 637-line copies (issue #1197).\n'
            '///\n'
            '/// The adapter state and the private query/index/serialization\n'
            '/// helpers live in the `store_internals.dart` part base\n'
            '/// (`_PersistentStoreState`); the public surface here is unchanged.',
          )
          ..constructors.add(_adapterDelegatingConstructor())
          ..methods.addAll([
            // `_snapshot` stays on the root, not the part base: it composes
            // the root's public `query`, which the base must not depend on.
            queryMethod(coreVersion),
            snapshotMethod(coreVersion),
            ..._adapterPublicMethods(_durableShape, coreVersion),
          ])
          ..implements.add(refer('ZfaStoreAdapter<T>', zuraffaCoreUrl));
        b.extend = refer('_PersistentStoreState<T>');
      }),
    );
  });

  /// The `store_internals.dart` part: the private state base carrying the
  /// adapter fields and the query/index/serialization helpers
  /// (zuraffa_codegen#2598). A part carries no imports — it sees the root's —
  /// and every member is private, so the emitted public API is identical to
  /// the single-file adapter. The root `extends` this base rather than mixing
  /// in a mixin: a mixin over the root would need `on PersistentStoreDataSource<T>`,
  /// i.e. the class itself, which is recursive.
  Library _adapterPartLibrary(String coreVersion) => Library((lib) {
    lib.directives.add(Directive.partOf('../persistent_store_adapter.dart'));
    lib.body.add(
      Class((b) {
        b
          ..name = '_PersistentStoreState'
          ..abstract = true
          ..types.add(_entityType(coreVersion))
          ..docs.add(
            '/// The shared adapter state and its private helpers\n'
            '/// (zuraffa_codegen#2598). The single public root\n'
            '/// `PersistentStoreDataSource` extends this; every member\n'
            '/// here is private, so the emitted public API is unchanged.',
          )
          ..constructors.add(_adapterConstructor(_durableShape, coreVersion))
          ..fields.addAll(_adapterFields(_durableShape, coreVersion))
          ..methods.addAll(_adapterPrivateHelpers(_durableShape));
      }),
    );
  });

  /// Emits a part file with a plain [DartEmitter] (no allocator, so no imports
  /// are injected into the part — a part carries none and sees the root's)
  /// followed by [DartFormatter], which repairs the glued emission the
  /// code_builder emitter produces for a mixin in a part
  /// (zuraffa_codegen#1866). The root keeps [CodeBuilderFactory.emit], which
  /// needs the allocator for its real imports.
  String _emitPart(Library library) {
    final emitter = DartEmitter(
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    final sink = library.accept<StringSink>(emitter);
    return DartFormatter(languageVersion: DartFormatter.latestLanguageVersion)
        .format(sink.toString());
  }

  /// The split adapter as root + part files, keyed by path
  /// (zuraffa_codegen#2598): the root `persistent_store_adapter.dart` and the
  /// `persistent_store_adapter/store_internals.dart` part of private helpers.
  Map<String, String> emitPersistentAdapterFiles(String coreVersion) => {
    persistentAdapterModule:
        '${header(coreVersion)}\n\n${CodeBuilderFactory.emit(_adapterRootLibrary(coreVersion))}',
    'lib/src/persistence/persistent_store_adapter/store_internals.dart':
        '${header(coreVersion)}\n\n${_emitPart(_adapterPartLibrary(coreVersion))}',
  };

  /// The one method a container needs to release an adapter's mutation stream
  /// (review #193): without it a scoped adapter keeps the feeding half of every
  /// watcher it ever served reachable for as long as the adapter lives.
  ///
  /// Every live `watchQuery` controller is completed too, and its store
  /// listener released (closing a controller does not invoke `onCancel`): a
  /// listener awaiting the next window would otherwise wait forever on an
  /// adapter that is gone. A paused subscription defers its done event, so the
  /// closes are bounded instead of awaited one by one.
  ///
  /// A mechanism-backed adapter then settles the mutations already in flight
  /// and releases the chain: a mutation issued after this point is refused by
  /// [_serialized] instead of writing to a disposed adapter.
  ///
  /// The settle is bounded by the adapter's `disposeTimeout` (issue #1197).
  /// When the chain does not drain within it, the pending futures are kept
  /// instead of discarded: they are the only references to writes still
  /// running, so clearing them would leave a `_persist()` nobody can await
  /// again. The incomplete drain is reported as a [TimeoutException], and a
  /// later [dispose] call awaits the same futures.
  Method disposeMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'dispose'
      ..docs.add(
        [
          '/// Closes the mutation stream and completes every live watchQuery',
          '/// stream; a disposed adapter serves no watchers.',
          if (mechanism != PersistenceMechanism.inMemory) ...[
            '///',
            '/// A mechanism-backed adapter drains its in-flight mutations for',
            '/// `disposeTimeout` (30 seconds by default). When the chain does',
            '/// not drain in time, `dispose` throws a [TimeoutException] and',
            '/// keeps the pending futures, so a later `dispose()` awaits them',
            '/// again.',
          ],
        ].join('\n'),
      )
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        '_disposed = true;\n'
        'final watches = <StreamController<List<T>>>[..._watches.keys];\n'
        'for (final controller in watches) {\n'
        '  _watches.remove(controller)?.call();\n'
        '}\n'
        'await Future.wait<void>(<Future<void>>[\n'
        '  for (final controller in watches) controller.close(),\n'
        ']).timeout(const Duration(seconds: 1), onTimeout: () => const <void>[]);\n'
        '${mechanism == PersistenceMechanism.inMemory ? '' : _settleChainBlock}'
        'await _changes.close();',
      ),
  );

  /// The chain release `dispose` runs on a mechanism-backed adapter.
  ///
  /// A drained chain is released; an undrained one stays in `_mutations` and
  /// is reported, never silently discarded (issue #1197).
  static const String _settleChainBlock =
      'final pending = <Future<void>>[_barrier, ..._mutations.values];\n'
      'try {\n'
      '  await Future.wait<void>(pending).timeout(_disposeTimeout);\n'
      '} on TimeoutException {\n'
      '  // Kept, never cleared: these futures are the only references to\n'
      '  // writes still running, so a later dispose() can await them again.\n'
      '  await _changes.close();\n'
      '  throw TimeoutException(\n'
      '    \'dispose timed out after \$_disposeTimeout with '
      '\${_mutations.length} mutation(s) still running; they stay tracked '
      'for a later dispose()\',\n'
      '    _disposeTimeout,\n'
      '  );\n'
      '}\n'
      '_mutations.clear();\n';

  /// Notifies every [watch] listener that the adapter mutated the store.
  ///
  /// A disposed adapter has nothing to notify — [dispose] closed the stream —
  /// so a late mutation is a no-op instead of a `StateError` (review #193).
  Method notifyMethod() => Method(
    (m) => m
      ..name = '_notify'
      ..returns = refer('void')
      ..body = Code(
        'if (_changes.isClosed) return;\n'
        '_changes.add(null);',
      ),
  );

  Method descriptorGetter(String coreVersion) => Method(
    (m) => m
      ..name = 'descriptor'
      ..type = MethodType.getter
      ..returns = refer('ZorphyEntityDescriptor<T>', zorphyUrlForKernel(coreVersion))
      ..annotations.add(refer('override'))
      ..body = Code('return _descriptor;'),
  );

  Method readMethod() => Method(
    (m) => m
      ..name = 'read'
      ..returns = refer('Future<Result<T?, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
      )
      ..body = Code(
        'return Result<T?, AppFailure>.ok(_store.read<T>(_descriptor, key));',
      ),
  );

  Method readAllMethod() => Method(
    (m) => m
      ..name = 'readAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..body = refer('Result<List<T>, AppFailure>')
          .property('ok')
          .call([
            refer('List<T>').property('unmodifiable').call([
              refer('_store')
                  .property('readAll')
                  .call([refer('_descriptor')], {}, [refer('T')]),
            ]),
          ])
          .returned
          .statement,
  );

  /// The `upsert` arm of [emitAdapter].
  ///
  /// The write itself is
  /// [PersistenceAdapterMutationEmitters.upsertWriteMethod], beside the
  /// per-key chain it rides.
  Method upsertMethod(PersistenceMechanism mechanism) =>
      upsertWriteMethod(mechanism);

  /// The `patch` arm of [emitAdapter].
  ///
  /// The write itself is
  /// [PersistenceAdapterMutationEmitters.patchWriteMethod], beside the
  /// per-key chain it rides.
  Method patchMethod(PersistenceMechanism mechanism, String coreVersion) =>
      patchWriteMethod(mechanism, coreVersion);
}
