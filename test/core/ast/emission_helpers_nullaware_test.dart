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

TypeReference _t() => TypeReference((b) => b..symbol = 'T');
TypeReference _k() => TypeReference((b) => b..symbol = 'K');
TypeReference _zfaStoreAdapter() => TypeReference(
  (b) => b
    ..symbol = 'ZfaStoreAdapter'
    ..types.add(_t()),
);
TypeReference _zfaSyncOutbox() => TypeReference(
  (b) => b
    ..symbol = 'ZfaSyncOutbox'
    ..types.addAll([_t(), _k()]),
);

// The current bodies, copied verbatim from the emitters on master (the
// byte-identity target). These are the generated bodies, not the emitter
// source.
const _current168 = r'return _store ?? parent?.store;';
const _current217 = r'''
final own = _services[T];
if (own is T) {
  return own;
}
return parent?.resolve<T>();''';
const _current328 = r'''
final adapter = _storeAdapters[descriptor.typeName];
if (adapter is ZfaStoreAdapter<T>) {
  return adapter;
}
return parent?.storeAdapter<T>(descriptor);''';
const _current373 = r'''
final outbox = _syncOutboxes[descriptor.typeName];
if (outbox is ZfaSyncOutbox<T, K>) {
  return outbox;
}
return parent?.syncOutbox<T, K>(descriptor);''';
const _current292 = r'''
if (_disposed) {
  throw const ZfaMisuseError(
    'ZfaContainer has been disposed',
    fixHint: 'Register adapters before dispose, or create a new container',
  );
}
if (_disposing) {
  throw ZfaMisuseError(
    'ZfaContainer.registerStoreAdapter during dispose',
    fixHint: 'Register adapters before dispose, not while it drains',
  );
}
final previous = _storeAdapters[adapter.descriptor.typeName];
if (identical(previous, adapter)) {
  return;
}
if (identical(parent?.storeAdapter<T>(adapter.descriptor), adapter)) {
  // The ancestor owns this adapter: borrow it and drop any adapter
  // this scope bound for the same descriptor. The displaced adapter
  // stays owned by this scope (its disposal stays queued here), and
  // the parent-owned adapter is not enqueued for disposal here.
  _storeAdapters.remove(adapter.descriptor.typeName);
  return;
}
_storeAdapters[adapter.descriptor.typeName] = adapter;
// A re-registration of an adapter already queued (for example restoring
// one the borrow path displaced) must not queue it twice: one drain
// disposes it once, in reverse registration order.
if (!_storeAdapterDisposals.any((a) => identical(a, adapter))) {
  _storeAdapterDisposals.add(adapter);
}''';

void main() {
  group('EmissionPatterns.storeGetterBody (null-aware fallback, #2501)', () {
    test('reproduces the current store getter byte-for-byte', () {
      expect(
        _render(EmissionPatterns.storeGetterBody()),
        _render(Code(_current168)),
      );
    });
  });

  group('EmissionPatterns.ancestorFallbackBody (null-aware service fallback, #2501)', () {
    test('reproduces the current _resolve body byte-for-byte', () {
      final body = EmissionPatterns.ancestorFallbackBody(
        variable: 'own',
        initializer: refer('_services').index(refer('T')),
        guardType: _t(),
        fallbackMethod: 'resolve',
        fallbackTypeArgs: [_t()],
        fallbackArgs: const [],
      );
      expect(_render(body), _render(Code(_current217)));
    });

    test('reproduces the current _storeAdapter body byte-for-byte', () {
      final body = EmissionPatterns.ancestorFallbackBody(
        variable: 'adapter',
        initializer: refer('_storeAdapters')
            .index(refer('descriptor').property('typeName')),
        guardType: _zfaStoreAdapter(),
        fallbackMethod: 'storeAdapter',
        fallbackTypeArgs: [_t()],
        fallbackArgs: [refer('descriptor')],
      );
      expect(_render(body), _render(Code(_current328)));
    });

    test('reproduces the current _syncOutbox body byte-for-byte', () {
      final body = EmissionPatterns.ancestorFallbackBody(
        variable: 'outbox',
        initializer: refer('_syncOutboxes')
            .index(refer('descriptor').property('typeName')),
        guardType: _zfaSyncOutbox(),
        fallbackMethod: 'syncOutbox',
        fallbackTypeArgs: [_t(), _k()],
        fallbackArgs: [refer('descriptor')],
      );
      expect(_render(body), _render(Code(_current373)));
    });
  });

  group(
    'EmissionPatterns.registerStoreAdapterBody (null-aware borrow, #2501)',
    () {
      test(
        'reproduces the current _registerStoreAdapter body byte-for-byte',
        () {
          expect(
            _render(EmissionPatterns.registerStoreAdapterBody()),
            _render(Code(_current292)),
          );
        },
      );
    },
  );
}
