import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_in_memory_emitters.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../support/zuraffa_core_gate.dart';

const SyncFactory factory = SyncFactory();
const String version = '9.9.9';

/// Pairing test for [SyncInMemoryEmitters] (AGENTS.md rule 11): the extension is the
/// in-memory module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
///
/// The behavioral tests below execute the emitted module in a throwaway
/// package (the `_runInMemorySuite` harness) rather than only pinning its
/// emitted text, so the fix is proven at runtime, not by substring.
void main() {
  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.inMemoryPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('inMemoryLibrary is exactly the emitted in-memory module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.inMemoryLibrary()));
  });

  test('the in-memory module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.inMemoryLibrary());
    expect(body, contains('InMemorySyncTransport'));
    expect(factory.inMemoryClass().name, 'InMemorySyncTransport');
    expect(
      body,
      contains(r"message: 'the in-memory remote no longer holds $cursor',"),
    );
  });

  test('push snapshots the batch: mutating the caller map after push does not '
      'change pushed.single', () async {
    final result = await _runInMemorySuite(_snapshotSuite);
    expect(
      result.exitCode,
      0,
      reason:
          'emitted in-memory module must reject post-push caller mutation:\n'
          '${result.stdout}\n${result.stderr}',
    );
  });

  test('a cursor from before a seed is rejected with SyncCursorRejectedFailure '
      'instead of a divergent delta', () async {
    final result = await _runInMemorySuite(_preSeedCursorSuite);
    expect(
      result.exitCode,
      0,
      reason:
          'emitted in-memory module must reject pre-seed cursors:\n'
          '${result.stdout}\n${result.stderr}',
    );
  });

  test(
    'full and post-seed pulls still succeed and answer the post-seed remote',
    () async {
      final result = await _runInMemorySuite(_postSeedPullsSuite);
      expect(
        result.exitCode,
        0,
        reason:
            'emitted in-memory module must still serve full and post-seed '
            'pulls after a seed:\n'
            '${result.stdout}\n${result.stderr}',
      );
    },
  );

  test('a seed that adds keys without removing any keeps the pre-seed cursor '
      'reconstructable', () async {
    final result = await _runInMemorySuite(_nonRemovingSeedKeepsPreSeedCursor);
    expect(
      result.exitCode,
      0,
      reason:
          'emitted in-memory module must accept a pre-seed cursor after a '
          'non-removing seed (the seed is in _history, so v0 reconstructs the '
          'current state):\n'
          '${result.stdout}\n${result.stderr}',
    );
  });

  test('a non-removing seed on a non-empty remote keeps earlier cursors '
      'reconstructable', () async {
    final result = await _runInMemorySuite(
      _nonRemovingSeedOnNonEmptyKeepsCursors,
    );
    expect(
      result.exitCode,
      0,
      reason:
          'emitted in-memory module must keep earlier cursors reconstructable '
          'after a non-removing seed:\n'
          '${result.stdout}\n${result.stderr}',
    );
  });
}

/// Runs [suite] in a throwaway package holding the CURRENTLY EMITTED
/// in-memory transport, so the emitted bytes are executed rather than only
/// asserted. Resolves zuraffa_core / zorphy_annotation from this checkout's pub
/// cache and runs [suite] with `dart test`. Returns the child process result.
Future<ProcessResult> _runInMemorySuite(String suite) async {
  final coreRoot = resolvedPackageRoot('zuraffa_core');
  final annotationRoot = resolvedPackageRoot('zorphy_annotation');
  if (coreRoot == null || annotationRoot == null) {
    fail(
      'could not resolve zuraffa_core/zorphy_annotation from '
      '.dart_tool/package_config.json — the behavioral gate needs both',
    );
  }

  final temp = await Directory.systemTemp.createTemp('zcg_2130_');
  addTearDown(() => temp.delete(recursive: true));

  final library = factory
      .emit(coreVersion: version)
      .singleWhere((op) => op.path == SyncFactory.inMemoryPath)
      .content!;
  Future<void> write(String relative, String content) async {
    final file = File('${temp.path}/$relative');
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  await write('pubspec.yaml', '''
name: l3_in_memory_behavior
publish_to: none
environment:
  sdk: $emittedSdkConstraint
dependencies:
  zuraffa_core: any
  zorphy_annotation: any
  test: any
dependency_overrides:
  zuraffa_core:
    path: ${coreRoot.path}
  zorphy_annotation:
    path: ${annotationRoot.path}
''');
  await write('lib/src/sync/in_memory_sync_transport.dart', library);
  await write('test/in_memory_behavior_test.dart', suite);

  final pubCache = Platform.environment['PUB_CACHE'];
  final env = <String, String>{
    if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
  };
  final get = await Process.run(
    Platform.resolvedExecutable,
    const <String>['pub', 'get'],
    workingDirectory: temp.path,
    environment: env,
  );
  if (get.exitCode != 0) {
    fail(
      'dart pub get failed in the throwaway package:\n'
      '${get.stdout}\n${get.stderr}',
    );
  }
  return Process.run(
    Platform.resolvedExecutable,
    <String>['test', 'test/in_memory_behavior_test.dart'],
    workingDirectory: temp.path,
    environment: env,
  );
}

/// The emitted transport with a caller map mutated after push: pre-fix
/// `pushed.add(patches)` stores the caller's map by reference, so `pushed.single`
/// shows the added key and is still mutable.
const String _snapshotSuite = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_in_memory_behavior/src/sync/in_memory_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

void main() {
  test('pushed.single is a snapshot, not the caller map', () async {
    final patches = <String, DocPatch>{'k1': const DocPatch({'id': 'a'})};
    final transport = InMemorySyncTransport<Doc, String>(remote: <String, DocPatch>{});
    await transport.push(patches, idempotencyKey: 'k1');
    patches['k2'] = const DocPatch({'id': 'b'});
    expect(
      transport.pushed.single.keys.toList(),
      <String>['k1'],
      reason: 'pushed.single must be a snapshot, not the caller map',
    );
    expect(
      () => transport.pushed.single['k2'] = const DocPatch({'id': 'c'}),
      throwsUnsupportedError,
      reason: 'pushed.single must be unmodifiable',
    );
  });
}
''';

/// Seeds after a client pulled v0/v1, then pulls the stale v0 cursor: pre-fix
/// the delta replays the post-seed batches and silently drops the removed keys;
/// post-fix it must answer SyncCursorRejectedFailure.
const String _preSeedCursorSuite = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_in_memory_behavior/src/sync/in_memory_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

void main() {
  test('a pre-seed cursor is rejected, not answered with a divergent delta',
      () async {
    final transport =
        InMemorySyncTransport<Doc, String>(remote: <String, DocPatch>{
      'k1': const DocPatch({'id': 'a'}),
    });
    expect((await transport.remotePatches()).isOk, isTrue);
    await transport.push(
      <String, DocPatch>{'k2': const DocPatch({'id': 'b'})},
      idempotencyKey: 'k2',
    );
    expect((await transport.remotePatches(cursor: 'v0')).isOk, isTrue);
    transport.seed(<String, DocPatch>{'k3': const DocPatch({'id': 'c'})});
    final stale = await transport.remotePatches(cursor: 'v0');
    expect(
      stale.isOk,
      isFalse,
      reason: 'a cursor older than the last seed cannot reconstruct the '
          'removed state; it must be rejected',
    );
    expect(stale.errorOrNull, isA<SyncCursorRejectedFailure>());
  });
}
''';

/// After a seed the full pull answers the post-seed remote and the current
/// cursor answers an empty delta; pre-fix the full pull still worked but the
/// pre-seed path diverged — this pins that the fix did not break the happy path.
const String _postSeedPullsSuite = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_in_memory_behavior/src/sync/in_memory_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

void main() {
  test('full and post-seed pulls succeed after a seed', () async {
    final transport =
        InMemorySyncTransport<Doc, String>(remote: <String, DocPatch>{
      'k1': const DocPatch({'id': 'a'}),
    });
    await transport.push(
      <String, DocPatch>{'k2': const DocPatch({'id': 'b'})},
      idempotencyKey: 'k2',
    );
    transport.seed(<String, DocPatch>{'k3': const DocPatch({'id': 'c'})});
    final full = await transport.remotePatches();
    expect(full.isOk, isTrue, reason: 'cursor: null must always succeed');
    expect(full.valueOrNull!.patches.keys.toList(), <String>['k3']);
    final postSeed = await transport.remotePatches(cursor: 'v2');
    expect(postSeed.isOk, isTrue, reason: 'a post-seed cursor must succeed');
    expect(postSeed.valueOrNull!.patches, isEmpty);
    // a delta computed after the seed, from the post-seed base cursor:
    // must be exactly the new batch — not the seed batch, not removed keys.
    await transport.push(
      <String, DocPatch>{'k4': const DocPatch({'id': 'd'})},
      idempotencyKey: 'k4',
    );
    final delta = await transport.remotePatches(cursor: 'v2');
    expect(delta.isOk, isTrue, reason: 'a post-seed base cursor must succeed');
    expect(
      delta.valueOrNull!.patches.keys.toList(),
      <String>['k4'],
      reason: 'a post-seed cursor must compute the exact delta after the seed',
    );
  });
}
''';

/// A seed that only ADDS keys (empty remote -> one key) leaves the pre-seed
/// v0 cursor reconstructable: the seed is in _history, so the v0 delta is the
/// seed batch == the current state. This is the zuaffa#2740 regression: the
/// old _baseVersion rejected v0 even though it was reconstructable.
const String _nonRemovingSeedKeepsPreSeedCursor = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_in_memory_behavior/src/sync/in_memory_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

void main() {
  test('a non-removing seed leaves the pre-seed v0 reconstructable', () async {
    final transport = InMemorySyncTransport<Doc, String>();
    transport.seed(<String, DocPatch>{'k1': const DocPatch({'id': 'a'})});
    final v0 = await transport.remotePatches(cursor: 'v0');
    expect(
      v0.isOk,
      isTrue,
      reason: 'a seed that adds keys without removing any must not reject v0',
    );
    expect(
      v0.valueOrNull!.patches.keys.toList(),
      <String>['k1'],
      reason: 'the v0 delta is the seed batch == the current state',
    );
  });
}
''';

/// A seed that adds k3 and overwrites k1/k2 but removes NO key must not advance
/// the reconstructable floor, so the earlier v1 cursor stays reconstructable and
/// its delta still carries the newly added k3.
const String _nonRemovingSeedOnNonEmptyKeepsCursors = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_in_memory_behavior/src/sync/in_memory_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

void main() {
  test('a non-removing seed keeps the earlier v1 cursor reconstructable', () async {
    final transport = InMemorySyncTransport<Doc, String>();
    await transport.push(
      <String, DocPatch>{'k1': const DocPatch({'id': 'a'})},
      idempotencyKey: 'k1',
    );
    await transport.push(
      <String, DocPatch>{'k2': const DocPatch({'id': 'b'})},
      idempotencyKey: 'k2',
    );
    // non-removing seed: adds k3, overwrites k1/k2 values, removes no key.
    transport.seed(<String, DocPatch>{
      'k1': const DocPatch({'id': 'a2'}),
      'k2': const DocPatch({'id': 'b2'}),
      'k3': const DocPatch({'id': 'c'}),
    });
    final v1 = await transport.remotePatches(cursor: 'v1');
    expect(
      v1.isOk,
      isTrue,
      reason: 'a non-removing seed must not reject the earlier v1 cursor',
    );
    expect(
      v1.valueOrNull!.patches.keys,
      contains('k3'),
      reason: 'the v1 delta must still carry the newly added k3',
    );
  });
}
''';
