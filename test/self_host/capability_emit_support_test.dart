/// Pairs with `lib/src/self_host/capability_emit_support.dart`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_emit_support.dart';

/// The emitted source of [method], for shape assertions.
String emit(Method method) => method.accept(DartEmitter()).toString();

void main() {
  group('capabilityMethod', () {
    test('builds an @override method with its return type and body', () {
      final source = emit(
        capabilityMethod('now', 'return 1;', returnType: 'int'),
      );
      expect(source, contains('@override'));
      expect(source, contains('int now('));
      expect(source, contains('return 1;'));
    });

    test('adds required parameters in declaration order', () {
      final source = emit(
        capabilityMethod(
          'sleep',
          'await Future<void>.delayed(duration);',
          returnType: 'Future<void>',
          params: [(name: 'duration', type: 'Duration')],
        ),
      );
      expect(source, contains('Future<void> sleep(Duration duration)'));
    });

    test('adds optional parameters inside the optional group', () {
      final source = emit(
        capabilityMethod(
          't',
          'return key;',
          returnType: 'String',
          params: [(name: 'key', type: 'String')],
          optionalParams: [(name: 'params', type: 'Map<String, Object?>?')],
        ),
      );
      expect(
        source,
        contains('String t(String key, [Map<String, Object?>? params'),
      );
    });

    test('a getter carries the getter form', () {
      final source = emit(
        capabilityMethod(
          'activeLocale',
          "return 'en';",
          returnType: 'String',
          getter: true,
        ),
      );
      expect(source, contains('get activeLocale'));
    });

    test('static and async modifiers reach the emitted method', () {
      final staticSource = emit(
        capabilityMethod(
          '_bootId',
          'return _fallbackBootId;',
          returnType: 'String',
          override: false,
          static: true,
        ),
      );
      expect(staticSource, contains('static String _bootId()'));
      expect(staticSource, isNot(contains('@override')));

      final asyncSource = emit(
        capabilityMethod(
          '_fireAfter',
          'fire();',
          returnType: 'Future<void>',
          override: false,
          modifier: MethodModifier.async,
        ),
      );
      expect(asyncSource, contains('Future<void> _fireAfter() async'));
    });

    test('docs are attached above the method', () {
      final source = emit(
        capabilityMethod(
          'refresh',
          '_cache = null;',
          returnType: 'void',
          docs: ['/// Drops the cached rows.'],
        ),
      );
      expect(source, contains('/// Drops the cached rows.'));
    });
  });

  group('capabilitySessionMethods', () {
    test('is the three SessionService members in declaration order', () {
      final methods = capabilitySessionMethods();
      expect(methods.map((m) => m.name), ['read', 'write', 'clear']);
    });

    test(
      'read returns Object? for a key, write takes a value, clear is void',
      () {
        final methods = capabilitySessionMethods();
        final sources = methods.map(emit).toList();
        expect(sources[0], contains('Object? read(String key)'));
        expect(sources[1], contains('void write(String key, Object? value, )'));
        expect(sources[2], contains('void clear()'));
        expect(sources[2], contains('_tokens.clear();'));
      },
    );

    test('the persist branch routes write and clear through the store', () {
      final sources = capabilitySessionMethods(persist: true)
          .map(emit)
          .toList();
      expect(sources[1], contains('_pendingWrites.update(key, (n) => n + 1'));
      expect(sources[1], contains('final generation = _generation;'));
      expect(
        sources[1],
        contains(
          'unawaited(_enqueue(() => _persist(store, key, value, generation)));',
        ),
      );
      expect(
        sources[2],
        contains('unawaited(_enqueue(() => _clearStore(store, keys)));'),
      );
    });
  });
}
