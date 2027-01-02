import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/emission_helpers.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

/// Renders a body through the generator's real pipeline so the comparison is
/// byte-for-byte on the formatted result.
String _render(Code body) {
  final lib = Library(
    (b) => b.body.add(
      Method(
        (m) => m
          ..name = '_f'
          ..returns = refer('void')
          ..body = body,
      ),
    ),
  );
  return CodeBuilderFactory.emit(lib);
}

// The current emissions, captured verbatim from the emitters. Each test
// asserts the AST builder renders the same bytes.

const _registerRef = r'''
if (_disposed) {
  throw const ZfaMisuseError(
    'ZfaContainer has been disposed',
    fixHint: 'Register bindings before dispose, or create a new container',
  );
}
_services[T] = service;''';

const _registerOutboxRef = r'''
if (_disposed) {
  throw const ZfaMisuseError(
    'ZfaContainer has been disposed',
    fixHint: 'Register bindings before dispose, or create a new container',
  );
}
_syncOutboxes[descriptor.typeName] = outbox;''';

const _reconcilePatchRef = r'''
try {
  await _rows.erase(
    _descriptor.typeName,
    zfaCanonicalKeyText(
      zfaEncodePrincipalKey(
        _descriptor,
        _descriptor.zfaPrincipalKeyOf(written),
      ),
    ),
  );
  final T? mirror = _store.read<T>(_descriptor, key);
  if (mirror != null) await _persist(mirror);
} on Object catch (_) {
  // Best effort: the caller answers the patch failure it saw.
}''';

const _requireStoreRef = r'''
if (registry.typeNames.isEmpty) {
  throw const ZfaMisuseError(
    'ZfaContainer.store was resolved before bootstrap',
    fixHint: 'Call ZuraffaBootstrap.run before resolving the store',
  );
}
final existing = store;
if (existing != null) {
  return existing;
}
final parent = this.parent;
if (parent != null) {
  // A profile child never owns a store: the root store is the
  // family one.
  return parent.requireStore();
}
return _store = ZfaStore(registry: registry);''';

const _disposeRef = r'''
if (_disposed || _disposing) {
  return;
}
_disposing = true;
try {
  final failed = <ZfaStoreAdapter<ZorphyEntityBase<Object?>>>[];
  final failures = <Object>[];
  for (final adapter in _storeAdapterDisposals.reversed) {
    try {
      await adapter.dispose();
    } on Object catch (error) {
      failed.add(adapter);
      failures.add(error);
    }
  }
  _storeAdapterDisposals
    ..clear()
    ..addAll(failed.reversed);
  if (failures.isNotEmpty) {
    throw AppFailure.storage(
      message:
          'ZfaContainer.dispose could not drain ${failures.length} store '
          'adapter(s); they stay registered for a retry: '
          "${failures.join('; ')}",
    );
  }
  _disposed = true;
  _storeAdapters.clear();
  _syncOutboxes.clear();
  _services.clear();
} finally {
  // Reset the in-flight guard unconditionally: a drain that threw an
  // unexpected error must not leave the container disabled, and the
  // failed adapters stay queued for a retry.
  _disposing = false;
}''';

void main() {
  group('EmissionPatterns.diRegisterBody', () {
    test('register reproduces the current _services binding byte-for-byte', () {
      final actual = _render(
        EmissionPatterns.diRegisterBody(
          refer('_services').index(refer('T')),
          refer('service'),
        ),
      );
      expect(actual, _render(Code(_registerRef)));
    });

    test('registerOutbox reproduces the current _syncOutboxes binding byte-for-byte', () {
      final actual = _render(
        EmissionPatterns.diRegisterBody(
          refer('_syncOutboxes')
              .index(refer('descriptor').property('typeName')),
          refer('outbox'),
        ),
      );
      expect(actual, _render(Code(_registerOutboxRef)));
    });
  });

  group('EmissionPatterns.reconcilePatchBody', () {
    test('reproduces the current best-effort reconcile byte-for-byte', () {
      expect(
        _render(EmissionPatterns.reconcilePatchBody()),
        _render(Code(_reconcilePatchRef)),
      );
    });
  });

  group('EmissionPatterns.requireStoreBody', () {
    test('reproduces the current guarded requireStore byte-for-byte', () {
      expect(
        _render(EmissionPatterns.requireStoreBody()),
        _render(Code(_requireStoreRef)),
      );
    });
  });

  group('EmissionPatterns.disposeBody', () {
    test('reproduces the current drain-with-finally dispose byte-for-byte', () {
      expect(
        _render(EmissionPatterns.disposeBody()),
        _render(Code(_disposeRef)),
      );
    });
  });
}
