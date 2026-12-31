// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
part of 'durable_storage_factory.dart';

// ---------------------------------------------------------------------------
// Shared owner-lock + projection core (zuraffa_codegen#2282)
// ---------------------------------------------------------------------------

/// Engine methods that are byte-identical across backends: they live in the
/// shared projection core instead of each facade's `_Helpers` mixin.
const Set<String> _sharedProjectionMethodNames = <String>{
  'serialized',
  'indexOutboxEntry',
  'dropOutboxKey',
  'isTerminal',
  'noteTerminal',
};

/// Engine statics emitted once in the shared library (the single-owner
/// arbiter + the checkpoint key) instead of per facade. `_encodeEnvelope` is
/// jsonl-only and stays per-backend.
const Set<String> _sharedTopLevelStaticNames = <String>{
  'acquireOwner',
  'ownerAnswers',
  'releaseOwner',
  'checkpointKey',
};

/// State fields that live in the shared projection core (mixed into each
/// backend's state base) rather than duplicated in the per-backend base.
const Set<String> _sharedProjectionFields = <String>{
  'closed',
  'writeTail',
  'entryIdByKey',
  'terminalOrder',
};

/// Emits `durable_shared.dart`: the projection mixin and the process-wide
/// arbiter, emitted once and shared by both durable facades so the verbatim
/// duplication collapses to one copy (zuraffa_codegen#2282).
///
/// The mixin carries the four shared state fields and the five backend-
/// agnostic projection primitives; the top-levels carry the single-owner
/// arbiter and the checkpoint key. Both backends import this one library
/// instead of each emitting their own copies.
extension _DurableStorageSharedEmitters on DurableStorageFactory {
  /// Emits `durable_shared.dart`: the projection mixin and the process-wide
  /// arbiter, emitted once and shared by both durable facades so the verbatim
  /// duplication collapses to one copy (zuraffa_codegen#2282).
  ///
  /// The mixin carries the four shared state fields and the five backend-
  /// agnostic projection primitives; the top-levels carry the single-owner
  /// arbiter and the checkpoint key. Both backends import this one library
  /// instead of each emitting their own copies.
  Library emitDurableSharedLibrary() => Library(
    (lib) => lib
      ..directives.addAll([
        Directive.import('dart:async'),
        Directive.import('dart:convert'),
        Directive.import('dart:io'),
        Directive.import('package:zuraffa_core/durable.dart'),
        Directive.import('package:zuraffa_core/runtime.dart'),
      ])
      ..body.addAll([
        _sharedProjectionMixin(),
        // The process-wide single-owner arbiter + checkpoint key, shared by
        // both backends (identical bodies; the acquire takes the owner name
        // for the refusal message).
        _sharedAsTopLevel(_acquireOwnerMethod()),
        _sharedAsTopLevel(_ownerAnswersMethod()),
        _sharedAsTopLevel(_releaseOwnerMethod()),
        _sharedAsTopLevel(_checkpointKeyMethod()),
      ]),
  );

  /// The shared projection mixin: the four shared state fields and the five
  /// backend-agnostic projection primitives, emitted ONCE in
  /// `durable_shared.dart` and mixed into each backend's state base
  /// (zuraffa_codegen#2282).
  Mixin _sharedProjectionMixin() => Mixin(
    (m) => m
      ..name = 'DurableProjectionCore'
      ..docs.add(
        '/// The projection state and primitives every durable facade runs: '
        'the write queue, the keyed-read index and the terminal-order '
        'bookkeeping. Emitted once and mixed into each backend\'s state '
        'base, so the SQLite and JSONL facades share it instead of '
        'duplicating it (#2282).',
      )
      ..fields.addAll([
        _mutableField('closed', 'bool', 'false'),
        _mutableField('writeTail', 'Future<void>', 'Future<void>.value()'),
        _finalField(
          'entryIdByKey',
          'Map<String, Map<String, String>>',
          '<String, Map<String, String>>{}',
        ),
        _finalField('terminalOrder', 'List<String>', '<String>[]'),
      ])
      ..methods.addAll(
        <Method>[
          _serializedMethod(),
          _indexOutboxEntryMethod(),
          _dropOutboxKeyMethod(),
          _isTerminalMethod(),
          _noteTerminalMethod(),
        ].map(_sharedWithoutOverride),
      ),
  );
}

/// A method copy without the `override` annotation (a mixin cannot override
/// the interfaces it only helps the facade implement).
Method _sharedWithoutOverride(Method m) => Method(
  (m2) => m2
    ..name = m.name
    ..returns = m.returns
    ..requiredParameters.addAll(m.requiredParameters)
    ..optionalParameters.addAll(m.optionalParameters)
    ..modifier = m.modifier
    ..docs.addAll(m.docs)
    ..annotations.addAll(
      m.annotations.where((a) => !(a is Reference && a.symbol == 'override')),
    )
    ..types.addAll(m.types)
    ..body = m.body,
);

/// A static method as a library-level function (a mixin cannot hold `static`,
/// so the shared arbiter moves to top level with the body unchanged).
Method _sharedAsTopLevel(Method m) => Method(
  (m2) => m2
    ..name = m.name
    ..returns = m.returns
    ..requiredParameters.addAll(m.requiredParameters)
    ..optionalParameters.addAll(m.optionalParameters)
    ..modifier = m.modifier
    ..docs.addAll(m.docs)
    ..annotations.addAll(m.annotations)
    ..types.addAll(m.types)
    ..body = m.body,
);

/// The header for the shared durable core library (backend-neutral: it is
/// emitted once and imported by both facades, #2282). It carries the same
/// proof.v2 provenance as every other emitted file — a `backend:` token and
/// the `source:zuraffa_core@<coreVersion>` line — so it passes the header
/// conformance gates; without the core version it broke the self-host and
/// core-target provenance tests (#2282 review).
String _sharedLibraryHeader(String coreVersion) =>
    '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
    '// proof.v2 | package:host | layer:runtime | backend:shared | '
    'source:zuraffa_core@$coreVersion';
