import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';

import 'locked_zorphy_annotation.dart';

/// Behavioral regression tests for issue #1902 (arrrrny/zuraffa_codegen#1902):
/// the emitted `ZfaContainer` must
///
/// 1. let a `ZfaContainer.child(parent)` follow the parent's store instead of
///    pinning a copy of it (fix: the child factory passes `store: null`),
/// 2. borrow a parent adapter and DROP a displaced child binding for the same
///    descriptor (fix: the borrow branch removes the child's binding),
/// 3. reject a `registerStoreAdapter` during a drain and reset `_disposing` in
///    a `finally`, so a re-entrant register cannot CME the drain or leak.
///
/// The container is generated code, so the tests emit the bootstrap, compile
/// it against the real `zuraffa_core` and RUN a driver against the emitted
/// class — a green string assertion is not the reproduction (§2b).
///
/// Each test writes the emitted bootstrap into a throwaway package, resolves
/// it, runs `dart analyze --fatal-infos` and executes a driver that asserts
/// the behavior, exiting non-zero with the reason on failure.
void main() {
  final coreRoot = _packageRoot('zuraffa_core');
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json: '
      'the behavioral gate needs the resolved runtime dependency',
    );
    return;
  }

  test(
    'ZfaContainer.child(parent) follows the parent\'s store, not a stale copy '
    '(#1902 defect 1)',
    () async {
      await _runScenario(
        coreRoot: coreRoot,
        mainSource: r'''
import 'dart:io';

import 'package:zcg_issue1902_fixture/bootstrap.g.dart';
import 'package:zcg_issue1902_fixture/support.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main() async {
  final descriptor = const WidgetDescriptor();
  final boot = await ZuraffaBootstrap.run(
    descriptors: <ZorphyEntityDescriptor>[descriptor],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  if (boot.isErr) {
    stderr.writeln('run failed: ${boot.errorOrNull}');
    exitCode = 1;
    return;
  }
  final b = boot.valueOrNull!;
  final root = b.container;
  final initial = root.requireStore();
  final child = ZfaContainer.child(root);
  // Before any replacement the child resolves the parent's store (true in
  // both the fixed and the unfixed emitter).
  if (!identical(child.store, initial)) {
    stderr.writeln('child did not resolve the parent\'s store before a replacement');
    exitCode = 1;
    await b.dispose();
    return;
  }
  // The parent replaces its store after the child exists: a child that pinned
  // the old handle must still see the new one through its parent.
  final replacement = ZfaStore(
    registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[descriptor]),
  );
  root.store = replacement;
  if (!identical(child.store, replacement)) {
    stderr.writeln(
      'child.store is not the parent\'s store after a root replacement: '
      'the child pinned a stale copy (defect 1)',
    );
    exitCode = 1;
    await b.dispose();
    return;
  }
  // An explicit child override still works (the setter, not the parent).
  final override = ZfaStore(
    registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[descriptor]),
  );
  child.store = override;
  if (!identical(child.store, override)) {
    stderr.writeln('explicit child.store override did not take');
    exitCode = 1;
    await b.dispose();
    return;
  }
  await b.dispose();
  stdout.writeln('CHILD_STORE_FOLLOWS_OK');
}
''',
        marker: 'CHILD_STORE_FOLLOWS_OK',
      );
    },
  );

  test('registerStoreAdapter borrows a parent adapter and drops a displaced '
      'child binding (#1902 defect 2)', () async {
    await _runScenario(
      coreRoot: coreRoot,
      mainSource: r'''
import 'dart:io';

import 'package:zcg_issue1902_fixture/bootstrap.g.dart';
import 'package:zcg_issue1902_fixture/support.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap, ZfaContainer;

Future<void> main() async {
  final descriptor = const WidgetDescriptor();
  final boot = await ZuraffaBootstrap.run(
    descriptors: <ZorphyEntityDescriptor>[descriptor],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  if (boot.isErr) {
    stderr.writeln('run failed: ${boot.errorOrNull}');
    exitCode = 1;
    return;
  }
  final b = boot.valueOrNull!;
  final root = b.container;
  final adapterA = FakeAdapter(descriptor);
  final adapterB = FakeAdapter(descriptor);
  root.registerStoreAdapter(adapterA);
  final child = ZfaContainer.child(root);
  child.registerStoreAdapter(adapterB); // the child's own binding for the type
  child.registerStoreAdapter(adapterA); // the parent's adapter: must borrow, drop B
  final resolved = child.storeAdapter<Widget>(descriptor);
  if (!identical(resolved, adapterA)) {
    stderr.writeln(
      'child did not borrow the parent adapter: resolved '
      '${identical(resolved, adapterB) ? "the displaced child binding B" : resolved.runtimeType}',
    );
    exitCode = 1;
    await b.dispose();
    return;
  }
  await child.dispose();
  // The displaced child adapter stays owned by the child (its disposal is
  // queued), and the borrowed parent adapter is not the child's to release.
  if (adapterB.disposeCount != 1) {
    stderr.writeln('displaced child binding B was not released by the child');
    exitCode = 1;
    await b.dispose();
    return;
  }
  if (adapterA.disposeCount != 0) {
    stderr.writeln('the borrowed parent adapter A was disposed by the child');
    exitCode = 1;
    await b.dispose();
    return;
  }
  await b.dispose();
  stdout.writeln('ADAPTER_BORROW_OK');
}
''',
      marker: 'ADAPTER_BORROW_OK',
    );
  });

  test('dispose() rejects a register during the drain and resets _disposing in '
      'a finally (#1902 defect 3)', () async {
    await _runScenario(
      coreRoot: coreRoot,
      mainSource: r'''
import 'dart:io';

import 'package:zcg_issue1902_fixture/bootstrap.g.dart';
import 'package:zcg_issue1902_fixture/support.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap, ZfaContainer;

Future<void> main() async {
  final descriptor = const WidgetDescriptor();
  final boot = await ZuraffaBootstrap.run(
    descriptors: <ZorphyEntityDescriptor>[descriptor],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  if (boot.isErr) {
    stderr.writeln('run failed: ${boot.errorOrNull}');
    exitCode = 1;
    return;
  }
  final b = boot.valueOrNull!;
  final container = b.container;
  final blocking = FakeAdapter(descriptor, blockDispose: true);
  final quick = FakeAdapter(descriptor);
  final intruder = FakeAdapter(descriptor);
  container.registerStoreAdapter(blocking);
  container.registerStoreAdapter(quick);
  final draining = container.dispose();
  await blocking.disposeStarted.future; // the drain is in flight; _disposing == true
  Object? registerError;
  try {
    container.registerStoreAdapter(intruder);
  } catch (error) {
    registerError = error;
  }
  blocking.release.complete();
  try {
    await draining; // must not throw ConcurrentModificationError
  } catch (error) {
    stderr.writeln('dispose() threw during the drain (CME or worse): $error');
    exitCode = 1;
    return;
  }
  if (registerError == null) {
    stderr.writeln(
      'registerStoreAdapter during a drain was NOT rejected (defect 3)',
    );
    exitCode = 1;
    return;
  }
  if (registerError is! ZfaMisuseError) {
    stderr.writeln('the drain rejection was ${registerError.runtimeType}, '
        'not ZfaMisuseError');
    exitCode = 1;
    return;
  }
  if (container.storeAdapter<Widget>(descriptor) != null) {
    stderr.writeln('the intruder registered during the drain was not rejected');
    exitCode = 1;
    return;
  }
  if (blocking.disposeCount != 1 || quick.disposeCount != 1) {
    stderr.writeln('the drain did not complete cleanly: '
        'blocking=${blocking.disposeCount} quick=${quick.disposeCount}');
    exitCode = 1;
    return;
  }
  stdout.writeln('DRAIN_REJECT_OK');
}
''',
      marker: 'DRAIN_REJECT_OK',
    );
  });

  test('re-registering a queued adapter does not queue it twice: one drain '
      'disposes it once (#1930 dedupe)', () async {
    await _runScenario(
      coreRoot: coreRoot,
      mainSource: r'''
import 'dart:io';

import 'package:zcg_issue1902_fixture/bootstrap.g.dart';
import 'package:zcg_issue1902_fixture/support.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap, ZfaContainer;

Future<void> main() async {
  final descriptor = const WidgetDescriptor();
  final boot = await ZuraffaBootstrap.run(
    descriptors: <ZorphyEntityDescriptor>[descriptor],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  if (boot.isErr) {
    stderr.writeln('run failed: ${boot.errorOrNull}');
    exitCode = 1;
    return;
  }
  final b = boot.valueOrNull!;
  final root = b.container;
  final adapterA = FakeAdapter(descriptor);
  final adapterB = FakeAdapter(descriptor);
  root.registerStoreAdapter(adapterA); // queued once
  root.registerStoreAdapter(adapterB); // displaces A from the map; A stays queued
  root.registerStoreAdapter(adapterA); // restore A: must NOT queue it a second time
  await root.dispose();
  // reverse registration order: B then A, each exactly once. Without the
  // re-registration dedupe the restore would queue A again and A would be
  // disposed twice.
  if (adapterB.disposeCount != 1) {
    stderr.writeln('adapter B disposed ${adapterB.disposeCount}x, expected 1');
    exitCode = 1;
    return;
  }
  if (adapterA.disposeCount != 1) {
    stderr.writeln('adapter A disposed ${adapterA.disposeCount}x after restore, '
        'expected 1 (queued twice by the re-registration)');
    exitCode = 1;
    return;
  }
  stdout.writeln('ADAPTER_DEDUPE_OK');
}
''',
      marker: 'ADAPTER_DEDUPE_OK',
    );
  });

  test('dispose() rejects register/registerStoreAdapter/'
      'registerSyncOutbox with ZfaMisuseError (#2134)', () async {
    await _runScenario(
      coreRoot: coreRoot,
      mainSource: r'''
import 'dart:io';

import 'package:zcg_issue1902_fixture/bootstrap.g.dart';
import 'package:zcg_issue1902_fixture/support.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap, ZfaContainer;

Future<void> main() async {
  final descriptor = const WidgetDescriptor();
  final boot = await ZuraffaBootstrap.run(
    descriptors: <ZorphyEntityDescriptor>[descriptor],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  if (boot.isErr) {
    stderr.writeln('run failed: ${boot.errorOrNull}');
    exitCode = 1;
    return;
  }
  final b = boot.valueOrNull!;
  final container = b.container;
  // Sanity: the three registration APIs work before dispose.
  container.register('pre-dispose');
  container.registerStoreAdapter(FakeAdapter(descriptor));
  await container.dispose(); // clean drain: _disposed becomes true

  Object? registerError;
  try {
    container.register('after-dispose');
  } catch (error) {
    registerError = error;
  }
  if (registerError == null) {
    stderr.writeln('register after dispose was NOT rejected (#2134)');
    exitCode = 1;
    return;
  }
  if (registerError is! ZfaMisuseError) {
    stderr.writeln(
      'register after dispose threw ${registerError.runtimeType}, '
      'not ZfaMisuseError',
    );
    exitCode = 1;
    return;
  }

  Object? adapterError;
  try {
    container.registerStoreAdapter(FakeAdapter(descriptor));
  } catch (error) {
    adapterError = error;
  }
  if (adapterError == null) {
    stderr.writeln('registerStoreAdapter after dispose was NOT rejected (#2134)');
    exitCode = 1;
    return;
  }
  if (adapterError is! ZfaMisuseError) {
    stderr.writeln(
      'registerStoreAdapter after dispose threw ${adapterError.runtimeType}, '
      'not ZfaMisuseError',
    );
    exitCode = 1;
    return;
  }

  final codec = zfaDescriptorOutboxCodec<Widget, String>(
    descriptor,
    patchFromWire: (wire) => const BoundaryOk<ZorphyPatch<Widget>>(WidgetPatch()),
  );
  final outbox = ZfaSyncOutbox<Widget, String>(
    storage: InMemoryOutboxStorage(),
    codec: codec,
  );
  Object? outboxError;
  try {
    container.registerSyncOutbox(descriptor, outbox);
  } catch (error) {
    outboxError = error;
  }
  if (outboxError == null) {
    stderr.writeln('registerSyncOutbox after dispose was NOT rejected (#2134)');
    exitCode = 1;
    return;
  }
  if (outboxError is! ZfaMisuseError) {
    stderr.writeln(
      'registerSyncOutbox after dispose threw ${outboxError.runtimeType}, '
      'not ZfaMisuseError',
    );
    exitCode = 1;
    return;
  }

  // Nothing leaked: the rejected registrations left every map untouched.
  if (container.storeAdapter<Widget>(descriptor) != null) {
    stderr.writeln('a rejected registerStoreAdapter leaked an adapter');
    exitCode = 1;
    return;
  }
  if (container.syncOutbox<Widget, String>(descriptor) != null) {
    stderr.writeln('a rejected registerSyncOutbox leaked an outbox');
    exitCode = 1;
    return;
  }
  if (container.resolve<String>() != null) {
    stderr.writeln('a rejected register leaked a binding');
    exitCode = 1;
    return;
  }
  stdout.writeln('DISPOSE_GUARD_OK');
}
''',
      marker: 'DISPOSE_GUARD_OK',
    );
  });

  test('a failed dispose() keeps the scope retryable: registration still '
      'works and the retry completes (#2134)', () async {
    await _runScenario(
      coreRoot: coreRoot,
      mainSource: r'''
import 'dart:io';

import 'package:zcg_issue1902_fixture/bootstrap.g.dart';
import 'package:zcg_issue1902_fixture/support.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap, ZfaContainer;

Future<void> main() async {
  final descriptor = const WidgetDescriptor();
  final boot = await ZuraffaBootstrap.run(
    descriptors: <ZorphyEntityDescriptor>[descriptor],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  if (boot.isErr) {
    stderr.writeln('run failed: ${boot.errorOrNull}');
    exitCode = 1;
    return;
  }
  final b = boot.valueOrNull!;
  final container = b.container;
  final failing = FakeAdapter(descriptor)..failOnce = true;
  final good = FakeAdapter(descriptor);
  container.registerStoreAdapter(failing);
  container.registerStoreAdapter(good);
  // First drain: the one-shot adapter fails, the aggregate is rethrown, and
  // the scope stays retryable (_disposed == false, _disposing == false).
  Object? firstError;
  try {
    await container.dispose();
  } catch (error) {
    firstError = error;
  }
  if (firstError == null) {
    stderr.writeln(
      'the first dispose() did not throw despite the failing adapter '
      '(precondition broken)',
    );
    exitCode = 1;
    return;
  }
  // Guardrail: a failed dispose() must NOT reject registration — _disposed is
  // still false while the drain is retryable.
  container.registerStoreAdapter(FakeAdapter(descriptor)); // must succeed
  // Retry dispose: completes cleanly and marks the scope disposed.
  await container.dispose();
  Object? afterError;
  try {
    container.registerStoreAdapter(FakeAdapter(descriptor));
  } catch (error) {
    afterError = error;
  }
  if (afterError == null) {
    stderr.writeln(
      'registerStoreAdapter after the successful retry dispose was NOT '
      'rejected (#2134)',
    );
    exitCode = 1;
    return;
  }
  if (afterError is! ZfaMisuseError) {
    stderr.writeln(
      'registerStoreAdapter after the retry dispose threw '
      '${afterError.runtimeType}, not ZfaMisuseError',
    );
    exitCode = 1;
    return;
  }
  if (failing.disposeCount != 2 || good.disposeCount != 1) {
    stderr.writeln(
      'dispose counts wrong: failing=${failing.disposeCount} '
      'good=${good.disposeCount} (expected 2/1)',
    );
    exitCode = 1;
    return;
  }
  stdout.writeln('DISPOSE_RETRY_OK');
}
''',
      marker: 'DISPOSE_RETRY_OK',
    );
  });
}

/// The support library the emitted package carries: a minimal `@ZorphyEntity`
/// stand-in (`Widget` + descriptor) and a counting/blocking store adapter that
/// delegates to the kernel's `InMemoryZfaStore` so a test can observe dispose
/// order, block the drain, or make a drain fail.
const String _supportSource = r'''
import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap, ZfaContainer;

final class Widget implements ZorphyEntityBase<String> {
  const Widget({required this.id, required this.name});

  final String id;

  final String name;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id, 'name': name};
}

Object? _idOf(Widget widget) => widget.id;

Object? _nameOf(Widget widget) => widget.name;

final class WidgetDescriptor implements ZorphyEntityDescriptor<Widget> {
  const WidgetDescriptor();

  @override
  String get typeName => 'Widget';

  @override
  int get schemaVersion => 1;

  @override
  Map<String, Object?> Function(Map<String, Object?>, int)? get migrateWire =>
      null;

  @override
  List<Field<Widget, Object?>> get fields => const <Field<Widget, Object?>>[
    Field<Widget, Object?>('id', _idOf),
    Field<Widget, Object?>('name', _nameOf),
  ];

  @override
  List<Field<Widget, Object?>> get principalKeyFields =>
      <Field<Widget, Object?>>[fields.first];

  @override
  ZorphyPatch<Widget> diff(Widget previous, Widget next) => const WidgetPatch();

  @override
  Widget applyPatch(Widget entity, ZorphyPatch<Widget> patch) =>
      patch.apply(entity);

  @override
  Map<String, Object?> toWire(Widget entity) =>
      <String, Object?>{'id': entity.id, 'name': entity.name};

  @override
  ZorphyBoundaryResult<Widget> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) => BoundaryOk<Widget>(
    Widget(id: raw['id']! as String, name: raw['name']! as String),
  );

  @override
  Field<Widget, Object?>? fieldByPath(String jsonPointer) => null;

  @override
  Set<String> conflictingPaths(
    ZorphyPatch<Widget> a,
    ZorphyPatch<Widget> b,
  ) => const <String>{};

  @override
  ZorphyPatch<Widget> composePatches(
    ZorphyPatch<Widget> a,
    ZorphyPatch<Widget> b,
  ) => a.compose(b);

  @override
  Map<String, Object?> encodeKey(Widget entity) =>
      <String, Object?>{'id': entity.id};

  @override
  ZorphyBoundaryResult<void> validateKey(Widget entity) =>
      const BoundaryOk<void>(null);

  @override
  String keyDigest(Widget entity) {
    final String text = '${entity.id}';
    return '2:id^@=${text.length}:$text|';
  }

  @override
  Object? keyComponent(Widget entity, String field) =>
      field == 'id' ? entity.id : null;

  @override
  List<ZorphyIndex<Widget>> get indexes => const <ZorphyIndex<Widget>>[];

  @override
  ZorphyBoundaryResult<Object?> decodeKey(Map<String, Object?> key) {
    final id = key['id'];
    if (id is String) return BoundaryOk<Object?>(id);
    return BoundaryErr<Object?>(
      targetType: 'Widget',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/id',
          expected: 'String',
          actual: id == null ? 'null' : id.runtimeType.toString(),
          code: id == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      ],
    );
  }
}

/// An empty patch: it applies to whatever it is given.
final class WidgetPatch implements ZorphyPatch<Widget> {
  const WidgetPatch();

  @override
  bool get isEmpty => true;

  @override
  bool get isNotEmpty => !isEmpty;

  @override
  Widget apply(Widget target) => target;

  @override
  ZorphyPatch<Widget> compose(ZorphyPatch<Widget> next) => this;

  @override
  ZorphyPatch<Widget> invert(Widget before) => this;

  @override
  Map<String, Object?> toWire() => <String, Object?>{};

  @override
  Set<String> get changedPaths => toWire().keys.map((key) => '/$key').toSet();
}

/// A store adapter over a fresh in-memory kernel store, with an observable
/// dispose: counts calls, can block the drain (test 3) or fail it.
class FakeAdapter implements ZfaStoreAdapter<Widget> {
  FakeAdapter(
    this._descriptor, {
    this.blockDispose = false,
    this.throwOnDispose = false,
  }) : _inner = InMemoryZfaStore<Widget>(
          store: ZfaStore(
            registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[_descriptor]),
          ),
          descriptor: _descriptor,
        );

  final ZorphyEntityDescriptor<Widget> _descriptor;
  final InMemoryZfaStore<Widget> _inner;
  final bool blockDispose;
  final bool throwOnDispose;
  /// When set, the next [dispose] throws once (then behaves normally), so a
  /// test can fail one drain and drive the retryable path (#2134).
  bool failOnce = false;
  final Completer<void> disposeStarted = Completer<void>();
  final Completer<void> release = Completer<void>();
  int disposeCount = 0;

  @override
  ZorphyEntityDescriptor<Widget> get descriptor => _descriptor;

  @override
  Future<Result<Widget?, AppFailure>> read(Object key) => _inner.read(key);

  @override
  Future<Result<List<Widget>, AppFailure>> readAll() => _inner.readAll();

  @override
  Future<Result<Widget, AppFailure>> decode(
    Map<String, Object?> raw, {
    ZfaComputePool? computePool,
  }) => _inner.decode(raw, computePool: computePool);

  @override
  Future<Result<Widget, AppFailure>> upsert(Widget entity) =>
      _inner.upsert(entity);

  @override
  Future<Result<Widget, AppFailure>> patch(Object key, ZorphyPatch<Widget> patch) =>
      _inner.patch(key, patch);

  @override
  Future<Result<Widget?, AppFailure>> compareAndSet(
    Object key,
    bool Function(Widget? current) predicate,
    Widget Function(Widget? current) next,
  ) => _inner.compareAndSet(key, predicate, next);

  @override
  Future<Result<bool, AppFailure>> delete(Object key) => _inner.delete(key);

  @override
  Future<Result<ZfaStoreMutation, AppFailure>> batch(
    void Function(ZfaStoreBatch batch) mutations,
  ) => _inner.batch(mutations);

  @override
  ZfaQuery<Widget> query({ZorphyFilter<Widget>? where}) =>
      _inner.query(where: where);

  @override
  Stream<List<Widget>> watch({ZorphyFilter<Widget>? where}) =>
      _inner.watch(where: where);

  @override
  Stream<List<Widget>> watchQuery(
    ZfaQuery<Widget> query, {
    Duration debounce = Duration.zero,
  }) => _inner.watchQuery(query, debounce: debounce);

  @override
  Future<Result<List<Widget>, AppFailure>> load() => _inner.load();

  @override
  Future<void> dispose() async {
    disposeCount++;
    if (!disposeStarted.isCompleted) disposeStarted.complete();
    if (failOnce) {
      failOnce = false;
      throw StateError('fake dispose boom (one-shot)');
    }
    if (blockDispose) await release.future;
    if (throwOnDispose) throw StateError('fake dispose boom');
    await _inner.dispose();
  }
}
''';

/// Writes [mainSource] (plus [libFiles]) into a throwaway package that depends
/// on the resolved `zuraffa_core`, analyzes it clean, runs the driver and
/// expects [marker] on stdout with exit 0.
Future<void> _runScenario({
  required Directory coreRoot,
  required String mainSource,
  required String marker,
  Map<String, String>? libFiles,
}) async {
  final files = <String, String>{...?libFiles};
  final temp = await Directory.systemTemp.createTemp('zcg_issue1902_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });
  File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
    'name: zcg_issue1902_fixture\n'
    'publish_to: none\n'
    'environment:\n  sdk: ^3.9.0\n'
    'dependencies:\n'
    '  sqlite3: ^3.0.0\n'
    '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
    '  zuraffa_core: any\n'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n'
    '  sqlite3: ^3.0.0\n',
  );
  files['lib/bootstrap.g.dart'] = const DiBootstrapFactory().emitBootstrap(
    const DiBootstrapSpec(
      processOwnerImport: 'process_idempotency_owner_provider.dart',
    ).copyWith(durableBackends: const <DurableStorageBackend>{}),
  );
  files['lib/process_idempotency_owner_provider.dart'] =
      const CapabilityFactory()
          .emit(
            coreVersion: _packageVersion(coreRoot),
            providers: <CapabilityProvider>[
              CapabilityProvider.processIdempotencyOwner,
            ],
          )
          .single
          .content!;
  files['lib/support.dart'] = _supportSource;
  for (final entry in files.entries) {
    final file = File(p.join(temp.path, entry.key));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }
  File(p.join(temp.path, 'bin', 'main.dart'))
    ..createSync(recursive: true)
    ..writeAsStringSync(mainSource);
  final get = await Process.run(Platform.resolvedExecutable, <String>[
    'pub',
    'get',
  ], workingDirectory: temp.path);
  expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
  final analyze = await Process.run(Platform.resolvedExecutable, <String>[
    'analyze',
    '--fatal-infos',
  ], workingDirectory: temp.path);
  expect(
    analyze.exitCode,
    0,
    reason: 'the emitted container does not analyze clean:\n${analyze.stdout}',
  );
  final run = await Process.run(Platform.resolvedExecutable, <String>[
    'run',
    'bin/main.dart',
  ], workingDirectory: temp.path);
  expect(
    run.exitCode,
    0,
    reason: 'the container scenario failed:\n${run.stdout}\n${run.stderr}',
  );
  expect(run.stdout, contains(marker));
}

/// The `version:` the package rooted at [root] declares.
String _packageVersion(Directory root) {
  final doc = loadYaml(
    File(p.join(root.path, 'pubspec.yaml')).readAsStringSync(),
  ) as YamlMap;
  return doc['version'] as String;
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
Directory? _packageRoot(String name) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == name) {
      final uri = entry['rootUri'] as String?;
      if (uri == null) return null;
      var path = uri;
      if (path.startsWith('file://')) path = path.substring('file://'.length);
      final dir = Directory(path);
      return dir.existsSync() ? dir : null;
    }
  }
  return null;
}
