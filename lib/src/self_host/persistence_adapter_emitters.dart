/// The persistent adapter emitters: the adapter entrypoints, the field/type
/// helpers, the method composition and the split root/part library builders
/// (split out of `PersistenceFactory`).
///
/// The construction and the remaining member emitters — the constructors and
/// the descriptor/read/readAll/upsert/patch/dispose/notify surface — live in
/// `persistence_adapter_crud_emitters.dart`; the serialized write arms in
/// `persistence_adapter_mutation_emitters.dart`, the query/stream members and
/// the `decode` pair in `persistence_adapter_stream_emitters.dart`, and the
/// atomic conditional write with the patch reconciliation in the
/// `persistence_adapter_cas_emitters.dart` part. This file keeps the
/// entrypoints `emitAdapter` calls, so the adapter surface is one import.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:zuraffa_codegen/src/version.dart';

import 'package:zuraffa_codegen/src/core/ast/emission_helpers.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_config.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_crud_emitters.dart';
export 'package:zuraffa_codegen/src/self_host/persistence_adapter_crud_emitters.dart';
part 'persistence_adapter_cas_emitters.dart';

/// The shared durable adapter class every mechanism wrapper extends.
const String persistentAdapterClass = 'PersistentStoreDataSource';

/// The mechanism whose shape the shared durable base emits: sqlite and
/// file_wal branch identically in every adapter emitter, so one representative
/// mechanism drives them.
const PersistenceMechanism _durableShape = PersistenceMechanism.fileWal;

/// Whether the emitted library for a [persistent] mechanism over kernel
/// [coreVersion] must carry its own `zorphy_annotation` import.
///
/// A durable mechanism imports no `zuraffa_core` umbrella, so it needs the
/// annotation import on every kernel; the in-memory mechanism follows the
/// kernel, because it imports the umbrella which re-exports the surface on
/// dev.68+. (zuraffa_codegen#2361 — the `||` is the durable seam. The allocator
/// dedups the resulting import away on dev.68+, so the emitted bytes there are
/// identical to the mutant's; this predicate, not the bytes, is what the
/// survivor had to be pinned through.)
bool zorphyAnnotationImportNeeded({
  required bool persistent,
  required String coreVersion,
}) => persistent || zorphyImportRequired(coreVersion);

extension PersistenceAdapterEmitters on PersistenceFactoryTarget {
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
  String emitAdapter(
    String coreVersion,
    PersistenceMechanism mechanism, {
    bool coreTarget = false,
  }) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    final spec = Library((lib) {
      lib.directives.addAll([
        // Imports: zuraffa_core re-exports the zorphy_annotation types the
        // in-memory adapter uses, so the CORE in-memory target needs no direct
        // zorphy_annotation import (keeps the core output --fatal-infos clean).
        // The persistent wrapper imports no zuraffa_core, so it needs
        // zorphy_annotation for ZorphyEntityBase on BOTH targets. The non-core
        // target keeps the historical zorphy_annotation import (merge-base
        // bytes). The proof.v2 header carries the layer. (The old core branch
        // dropped `dart:async` and the sibling — review F1 — and this target
        // split of zorphy_annotation keeps core clean without touching
        // non-core bytes — review F2.)
        if (!persistent) Directive.import('dart:async'),
        if (!persistent) Directive.import(zuraffaCoreUrl),
        if (zorphyAnnotationImportNeeded(
          persistent: persistent,
          coreVersion: coreVersion,
        ))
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
                  ? wrapperConstructor()
                  : adapterConstructor(
                      mechanism,
                      coreVersion,
                      coreTarget: coreTarget,
                    ),
            );
          if (persistent) {
            b.extend = refer('$persistentAdapterClass<T>');
          } else {
            b
              ..implements.add(refer('ZfaStoreAdapter<T>', zuraffaCoreUrl))
              ..fields.addAll(
                _adapterFields(mechanism, coreVersion, coreTarget: coreTarget),
              )
              ..methods.addAll(
                adapterMethods(mechanism, coreVersion, coreTarget: coreTarget),
              );
          }
        }),
      );
    });
    return '${header(coreVersion, coreTarget: coreTarget)}\n\n'
        '${CodeBuilderFactory.emit(
          spec,
          coreVersion: coreVersion,
          coreBarrelHide: kernelPersistenceHideFor(coreVersion, coreTarget: coreTarget),
        )}';
  }

  /// Emits the one shared durable adapter implementation.
  ///
  /// Every durable mechanism's member set is identical (the mechanism only
  /// names the wrapper class), so the base is emitted from the same emitters
  /// under one representative mechanism.
  String emitPersistentAdapterBase(String coreVersion) =>
      '${header(coreVersion)}\n\n'
      '${CodeBuilderFactory.emit(_adapterRootLibrary(coreVersion), coreVersion: coreVersion, coreBarrelHide: kernelPersistenceHideFor(coreVersion))}';

  /// The generic entity type parameter every adapter declares.
  ///
  /// Bounded `ZorphyEntityBase<Object?>`, exactly the bound
  /// `ZfaStoreAdapter<T>` declares: the raw `ZorphyEntityBase` reads as
  /// `ZorphyEntityBase<dynamic>` and is not strict-raw-type clean
  /// (zuraffa_codegen#1225).
  TypeReference _entityType(String coreVersion) => TypeReference(
    (t) => t
      ..symbol = 'T'
      ..bound = refer(
        'ZorphyEntityBase<Object?>',
        zorphyUrlForKernel(coreVersion),
      ),
  );

  /// The fields an adapter holds: the store port and the watch registry
  /// always, the durable chain only for a mechanism-backed adapter.
  List<Field> _adapterFields(
    PersistenceMechanism mechanism,
    String coreVersion, {
    bool coreTarget = false,
  }) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return [
      Field(
        (f) => f
          ..name = '_store'
          ..late = coreTarget
          ..modifier = FieldModifier.final$
          ..type = refer('ZfaStore', zuraffaCoreUrl),
      ),
      Field(
        (f) => f
          ..name = '_descriptor'
          ..late = coreTarget
          ..modifier = FieldModifier.final$
          ..type = refer(
            'ZorphyEntityDescriptor<T>',
            zorphyUrlForKernel(coreVersion),
          ),
      ),
      if (persistent)
        Field(
          (f) => f
            ..name = '_rows'
            ..late = coreTarget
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
            ..late = coreTarget
            ..modifier = FieldModifier.final$
            ..type = refer('Duration'),
        ),
    ];
  }

  /// The adapter's member set for [mechanism]: the kernel port methods plus
  /// the persistence-only read/write members.
  List<Method> adapterMethods(
    PersistenceMechanism mechanism,
    String coreVersion, {
    bool coreTarget = false,
  }) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return [
      descriptorGetter(coreVersion),
      readMethod(),
      readAllMethod(),
      decodeMethod(),
      decodeStrictHelperMethod(),
      decodePooledHelperMethod(),
      upsertMethod(mechanism),
      patchMethod(mechanism, coreVersion),
      compareAndSetMethod(mechanism),
      deleteMethod(mechanism),
      batchMethod(mechanism),
      queryMethod(coreVersion, coreTarget: coreTarget),
      snapshotMethod(coreVersion),
      watchMethod(coreVersion, coreTarget: coreTarget),
      watchQueryMethod(mechanism),
      disposeMethod(mechanism, coreTarget: coreTarget),
      notifyMethod(),
      if (persistent) serializedMethod(),
      if (persistent) serializedAllMethod(),
      if (persistent) reconcileMethod(),
      loadMethod(mechanism, coreTarget: coreTarget),
      if (persistent) ...[
        decodeAllMethod(coreTarget: coreTarget),
        persistMethod(mechanism),
        flushMethod(),
      ],
    ];
  }

  /// The public CRUD/watch members that stay on the root class
  /// (zuraffa_codegen#1866).
  List<Method> _adapterPublicMethods(
    PersistenceMechanism mechanism,
    String coreVersion, {
    bool coreTarget = false,
  }) => [
    descriptorGetter(coreVersion),
    readMethod(),
    readAllMethod(),
    decodeMethod(),
    decodeStrictHelperMethod(),
    decodePooledHelperMethod(),
    upsertMethod(mechanism),
    // #2598: the durable root delegates its patch to the private _patch on
    // the state base, keeping the root under the 600-LOC emitted ceiling.
    patchDelegatedMethod(coreVersion),
    compareAndSetMethod(mechanism),
    deleteMethod(mechanism),
    batchMethod(mechanism),
    watchMethod(coreVersion, coreTarget: coreTarget),
    watchQueryMethod(mechanism),
    disposeMethod(mechanism, coreTarget: coreTarget),
    loadMethod(mechanism, coreTarget: coreTarget),
  ];

  /// The private query/index/serialization helpers that move to the
  /// `store_internals.dart` part base (zuraffa_codegen#2598). The durable root
  /// extends that base; the helpers are methods on it beside the adapter
  /// fields, so they read the state directly (single-public-root shape).
  List<Method> _adapterPrivateHelpers(
    PersistenceMechanism mechanism,
    String coreVersion, {
    bool coreTarget = false,
  }) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return [
      notifyMethod(),
      if (persistent) serializedMethod(),
      if (persistent) serializedAllMethod(),
      if (persistent) reconcileMethod(),
      if (persistent) reconcileMirrorToDurableMethod(coreTarget: coreTarget),
      if (persistent) reconcileBucketToDurableMethod(coreTarget: coreTarget),
      if (persistent) reconcileMirrorToSnapshotMethod(coreTarget: coreTarget),
      if (persistent) reconcileBucketToSnapshotMethod(coreTarget: coreTarget),
      if (persistent) snapshotTouchedDurableMethod(),
      if (persistent) restoreDurableSnapshotMethod(),
      // #2598: the full patch body lives here as the private _patch; the
      // root's public patch delegates to it (patchDelegatedMethod), so the
      // root stays under the 600-LOC emitted ceiling.
      if (persistent) patchPartMethod(_durableShape, coreVersion),
      if (persistent) ...[
        decodeAllMethod(coreTarget: coreTarget),
        persistMethod(mechanism),
        flushMethod(),
      ],
    ];
  }

  /// The root library of the split adapter (zuraffa_codegen#2598): the proof
  /// header, the imports every part shares, the `part` directive, and the
  /// single public abstract base class carrying the CRUD/watch surface and
  /// delegating to the private state/helpers base in
  /// `persistent_store_adapter/store_internals.dart`. One public class (no
  /// base + facade split); the private base holds the state and helpers so the
  /// root can `extend` it instead of mixing it in — a mixin would need
  /// `on PersistentStoreDataSource<T>`, which is the class itself and
  /// therefore recursive.
  Library _adapterRootLibrary(
    String coreVersion, {
    bool coreTarget = false,
  }) => Library((lib) {
    // The root needs the rows seam for the store_internals part's
    // `PersistentStoreRows` on BOTH targets — dropping it on the core branch
    // left the part with an unresolved `PersistentStoreRows` (review F1).
    // zuraffa_core re-exports the zorphy_annotation types the root/part use,
    // so the CORE root needs no direct zorphy_annotation import (keeps core
    // --fatal-infos clean); the non-core root keeps the historical import
    // (merge-base bytes, review F2).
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
          ..constructors.add(adapterDelegatingConstructor())
          ..methods.addAll([
            // `_snapshot` stays on the root, not the part base: it composes
            // the root's public `query`, which the base must not depend on.
            queryMethod(coreVersion, coreTarget: coreTarget),
            snapshotMethod(coreVersion),
            ..._adapterPublicMethods(
              _durableShape,
              coreVersion,
              coreTarget: coreTarget,
            ),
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
  Library _adapterPartLibrary(
    String coreVersion, {
    bool coreTarget = false,
  }) => Library((lib) {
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
          ..constructors.add(
            adapterConstructor(
              _durableShape,
              coreVersion,
              coreTarget: coreTarget,
            ),
          )
          ..fields.addAll(
            _adapterFields(_durableShape, coreVersion, coreTarget: coreTarget),
          )
          ..methods.addAll(
            _adapterPrivateHelpers(
              _durableShape,
              coreVersion,
              coreTarget: coreTarget,
            ),
          );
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
    return DartFormatter(
      languageVersion: sdkLanguageVersion(emittedSdkConstraint),
    ).format(sink.toString());
  }

  /// The split adapter as root + part files, keyed by path
  /// (zuraffa_codegen#2598): the root `persistent_store_adapter.dart` and the
  /// `persistent_store_adapter/store_internals.dart` part of private helpers.
  Map<String, String> emitPersistentAdapterFiles(
    String coreVersion, {
    bool coreTarget = false,
  }) => {
    persistentAdapterModule:
        '${header(coreVersion, coreTarget: coreTarget)}\n\n${CodeBuilderFactory.emit(
          _adapterRootLibrary(coreVersion, coreTarget: coreTarget),
          coreVersion: coreVersion,
          coreBarrelHide: kernelPersistenceHideFor(coreVersion, coreTarget: coreTarget),
        )}',
    'lib/src/persistence/persistent_store_adapter/store_internals.dart':
        '${header(coreVersion, coreTarget: coreTarget)}\n\n${_emitPart(_adapterPartLibrary(coreVersion, coreTarget: coreTarget))}',
  };
}
