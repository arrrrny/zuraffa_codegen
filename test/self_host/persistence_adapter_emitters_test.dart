import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// The LOC of [source] (the bootstrap split test's counting).
int _adapterLineCount(String source) => source.split('\n').length;

/// Every field and method name (public and private, constructors excluded)
/// declared by [className] in [u]. The split moves members between the root
/// and the base class, so the pure-move compares the UNION against the
/// single class's members; constructors are excluded because the split leaves
/// a forwarding ctor on the root and the binding ctor in the base, both with
/// the same public signature (checked separately).
Set<String> _adapterMembers(CompilationUnit u, String className) {
  final out = <String>{};
  for (final d in u.declarations) {
    if (d is ClassDeclaration && d.namePart.typeName.lexeme == className) {
      for (final m in d.body.members) {
        if (m is FieldDeclaration) {
          for (final v in m.fields.variables) {
            out.add('field ${v.name.lexeme}');
          }
        } else if (m is MethodDeclaration) {
          out.add('method ${m.name.lexeme}');
        }
      }
    }
  }
  return out;
}

/// The parameter names (positional then named, in order) of the first
/// constructor of [className] in [u] — the public ctor signature.
List<String> _adapterCtorParamNames(CompilationUnit u, String className) {
  for (final d in u.declarations) {
    if (d is ClassDeclaration && d.namePart.typeName.lexeme == className) {
      for (final m in d.body.members) {
        if (m is ConstructorDeclaration) {
          return m.parameters.parameters
              .map((p) => p.name?.lexeme ?? '')
              .toList();
        }
      }
    }
  }
  return const [];
}

/// Pairing test for [PersistenceAdapterEmitters] (AGENTS.md rule 11): the
/// adapter class and its core members are asserted directly.
void main() {
  const factory = PersistenceFactory();

  test('adapterClass names one adapter per mechanism', () {
    expect(
      factory.adapterClass(PersistenceMechanism.inMemory),
      'InMemoryStoreDataSource',
    );
    expect(
      factory.adapterClass(PersistenceMechanism.sqlite),
      'SqliteStoreDataSource',
    );
    expect(
      factory.adapterClass(PersistenceMechanism.fileWal),
      'FileWalStoreDataSource',
    );
  });

  test('emitAdapter emits the mechanism adapter over the store port', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.emitAdapter('9.9.9', mechanism);
      expect(
        source,
        contains('final class ${factory.adapterClass(mechanism)}'),
      );
      if (mechanism == PersistenceMechanism.inMemory) {
        expect(source, contains('ZfaStoreAdapter<T>'));
      } else {
        // Issue #1197: the durable body is emitted once in the shared base,
        // and a mechanism file is a thin wrapper naming the backend.
        expect(
          source,
          contains('extends PersistentStoreDataSource<T>'),
          reason: mechanism.name,
        );
        expect(
          source,
          isNot(contains('persistent_rows.dart')),
          reason:
              '${mechanism.name}: a super formal carries no type, so the '
              'wrapper must not import the rows type it never names (#1281)',
        );
        expect(
          source,
          contains('persistent_store_adapter.dart'),
          reason: mechanism.name,
        );
        expect(
          source,
          isNot(contains('_serialized(')),
          reason: '${mechanism.name} must not carry its own durable body',
        );
      }
    }
  });

  test('every durable mechanism emits the same adapter body', () {
    String body(PersistenceMechanism mechanism) => factory
        .emitAdapter('9.9.9', mechanism)
        .replaceAll(factory.adapterClass(mechanism), '<Adapter>');

    expect(
      body(PersistenceMechanism.sqlite),
      body(PersistenceMechanism.fileWal),
      reason:
          'the shared durable base is emitted from one representative '
          'mechanism; a mechanism-specific emitter branch would silently '
          'leave one wrapper inheriting the other mechanism body',
    );
  });

  test('the durable wrapper forwards with super parameters (issue #1281)', () {
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final source = factory.emitAdapter('9.9.9', mechanism);
      expect(
        source,
        contains('super.store'),
        reason:
            '${mechanism.name}: the store is a positional super formal, not a '
            'typed ordinary parameter',
      );
      expect(
        source,
        contains('super.descriptor'),
        reason:
            '${mechanism.name}: the descriptor is a positional super formal',
      );
      expect(
        source,
        contains('required super.rows'),
        reason: '${mechanism.name}: rows is a required named super formal',
      );
      expect(
        source,
        contains('super.disposeTimeout = const Duration(seconds: 30)'),
        reason:
            '${mechanism.name}: disposeTimeout is an optional super formal '
            'keeping the existing default',
      );
      expect(
        source,
        isNot(contains('ZfaStore super.store')),
        reason:
            '${mechanism.name}: a super formal cannot carry a type annotation',
      );
      expect(
        source,
        isNot(contains('super(store')),
        reason:
            '${mechanism.name}: the explicit forwarding initializer is '
            'redundant once every parameter is a super formal',
      );
    }
  });

  test('the durable implementation is emitted once, in the shared base', () {
    final source = factory.emitPersistentAdapterBase('9.9.9');
    expect(
      source,
      contains('T extends ZorphyEntityBase<Object?>'),
      reason: 'the adapter bound must be explicit, never raw (#1225)',
    );
    expect(source, isNot(contains('ZorphyEntityBase>')));
    expect(source, contains('implements ZfaStoreAdapter<T>'));
    expect(source, contains('Future<void> dispose() async {'));
    expect(source, contains('Future<R> _serialized<R>('));
    expect(source, contains('persistent_rows.dart'));
  });

  test('adapterMethods carries every member, persistence members included', () {
    List<String> names(PersistenceMechanism mechanism) => factory
        .adapterMethods(mechanism)
        .map((method) => method.name ?? '<unnamed>')
        .toList();

    expect(names(PersistenceMechanism.inMemory), [
      'descriptor',
      'read',
      'readAll',
      'decode',
      'upsert',
      'patch',
      'compareAndSet',
      'delete',
      'batch',
      'query',
      '_snapshot',
      'watch',
      'watchQuery',
      'dispose',
      '_notify',
      'load',
    ]);
    expect(names(PersistenceMechanism.sqlite), [
      'descriptor',
      'read',
      'readAll',
      'decode',
      'upsert',
      'patch',
      'compareAndSet',
      'delete',
      'batch',
      'query',
      '_snapshot',
      'watch',
      'watchQuery',
      'dispose',
      '_notify',
      '_serialized',
      '_serializedAll',
      '_reconcilePatch',
      'load',
      '_decodeAll',
      '_persist',
      '_flush',
    ]);
  });

  test('the core members name their kernel port methods', () {
    expect(factory.descriptorGetter().name, 'descriptor');
    expect(factory.readMethod().name, 'read');
    expect(factory.readAllMethod().name, 'readAll');
    expect(factory.disposeMethod(PersistenceMechanism.fileWal).name, 'dispose');
    expect(factory.notifyMethod().name, '_notify');
    expect(factory.upsertMethod(PersistenceMechanism.sqlite).name, 'upsert');
    expect(factory.patchMethod(PersistenceMechanism.sqlite).name, 'patch');
    expect(
      factory.compareAndSetMethod(PersistenceMechanism.sqlite).name,
      'compareAndSet',
    );
  });
  test(
    'dispose drains the chain through a configurable timeout (issue #1197)',
    () {
      final source = factory
          .disposeMethod(PersistenceMechanism.fileWal)
          .body
          .toString();
      expect(
        source,
        contains('.timeout(_disposeTimeout)'),
        reason: 'the mutation drain timeout must be configurable',
      );
      expect(
        source,
        contains('on TimeoutException'),
        reason: 'an undrained chain must be reported, never silently dropped',
      );
      expect(source, contains('throw TimeoutException('));
      expect(
        RegExp(r'const Duration\(seconds: 1\)').allMatches(source).length,
        1,
        reason:
            'only the watch-controller close stays bounded at 1s (a paused '
            'subscription defers its done event); the mutation drain no longer '
            'truncates at 1s',
      );
    },
  );

  test('every mechanism marks disposal started before its first await', () {
    for (final mechanism in PersistenceMechanism.values) {
      final body = factory.disposeMethod(mechanism).body.toString();
      expect(
        body,
        startsWith('_disposed = true;'),
        reason:
            '$mechanism: a query stream obtained but not yet listened must '
            'not attach during disposal and survive it',
      );
    }
  });

  test('the emitted dispose documents its timeout (issue #1197)', () {
    final durableDocs = factory
        .disposeMethod(PersistenceMechanism.fileWal)
        .docs
        .join('\n');
    expect(
      durableDocs,
      contains('disposeTimeout'),
      reason: 'a caller must learn the drain bound is configurable',
    );
    expect(
      durableDocs,
      contains('TimeoutException'),
      reason: 'a shutdown path must know dispose can throw',
    );
    final inMemoryDocs = factory
        .disposeMethod(PersistenceMechanism.inMemory)
        .docs
        .join('\n');
    expect(
      inMemoryDocs,
      isNot(contains('TimeoutException')),
      reason: 'an in-memory adapter has no mutation chain to drain',
    );
  });

  test('the durable adapter emits root + part, each <=600 LOC, as a pure '
      'move (#1901, reusing #1866)', () {
    const coreVersion = '8.0.0-dev.66';
    final single = factory.emitPersistentAdapterBase(coreVersion);
    final split = factory.emitPersistentAdapterFiles(coreVersion);

    // Structure: the package path emits a root + a part, not one file, and
    // the part resolves back to the root.
    expect(split.keys, contains(persistentAdapterModule));
    final partPath = 'lib/src/persistence/persistent_store_adapter/impl.dart';
    expect(split.keys, contains(partPath));
    final root = split[persistentAdapterModule]!;
    final part = split[partPath]!;
    expect(root, contains("part 'persistent_store_adapter/impl.dart';"));
    expect(part, contains("part of '../persistent_store_adapter.dart';"));

    // Every emitted file is under the 600-LOC ceiling.
    expect(
      _adapterLineCount(root),
      lessThanOrEqualTo(600),
      reason: 'root is ${_adapterLineCount(root)} LOC',
    );
    expect(
      _adapterLineCount(part),
      lessThanOrEqualTo(600),
      reason: 'part is ${_adapterLineCount(part)} LOC',
    );

    // Pure move: every field and method (public and private) of the single
    // class is present exactly once across the split's root + base, and no
    // member is added or dropped (constructors aside — see the helper).
    final singleMembers = _adapterMembers(
      parseString(content: single).unit,
      persistentAdapterClass,
    );
    final splitMembers = <String>{
      ..._adapterMembers(
        parseString(content: root).unit,
        persistentAdapterClass,
      ),
      ..._adapterMembers(
        parseString(content: part).unit,
        '_PersistentAdapterBase',
      ),
    };
    expect(
      splitMembers.difference(singleMembers),
      isEmpty,
      reason: 'split adds members not in the single',
    );
    expect(
      singleMembers.difference(splitMembers),
      isEmpty,
      reason: 'split drops members from the single',
    );

    // The public constructor signature is unchanged (the root forwards to the
    // base's binding ctor with the same parameters).
    expect(
      _adapterCtorParamNames(
        parseString(content: root).unit,
        persistentAdapterClass,
      ),
      _adapterCtorParamNames(
        parseString(content: single).unit,
        persistentAdapterClass,
      ),
      reason: 'the root ctor signature changed',
    );
  });
}
