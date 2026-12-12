import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';

void main() {
  test('get returns a stored value and honours a lazy default', () {
    final store = ContextStore()..set('count', 3);
    expect(store.get<int>('count'), 3);
    expect(
      store.get<String>('missing', defaultValue: () => 'fallback'),
      'fallback',
    );
  });

  test('get throws for a missing key without a default', () {
    expect(() => ContextStore().get<int>('missing'), throwsStateError);
  });

  test('get throws when the key holds another type', () {
    final store = ContextStore()..set('count', 3);
    expect(() => store.get<String>('count'), throwsStateError);
  });

  test('getOrNull tolerates both absence and a type mismatch', () {
    final store = ContextStore()..set('count', 3);
    expect(store.getOrNull<int>('count'), 3);
    expect(store.getOrNull<String>('count'), isNull);
    expect(store.getOrNull<int>('missing'), isNull);
  });

  test('listeners fire on set and remove, and stop after removal', () {
    final store = ContextStore();
    var calls = 0;
    void listener() => calls++;
    store.addListener('key', listener);

    store.set('key', 1);
    expect(calls, 1);
    store.remove('key');
    expect(calls, 2);
    expect(store.has('key'), isFalse);
    expect(store.getOrNull<int>('key'), isNull);
    expect(store.toJson(), isEmpty);
  });

  test('removeListener detaches a callback', () {
    final store = ContextStore();
    var calls = 0;
    void listener() => calls++;
    store.addListener('key', listener);
    store.removeListener('key', listener);
    store.set('key', 1);
    expect(calls, 0);
  });

  test('a listener for one key does not fire for another', () {
    final store = ContextStore();
    var calls = 0;
    store.addListener('a', () => calls++);
    store.set('b', 1);
    expect(calls, 0);
  });

  test('has and toJson reflect the stored contents', () {
    final store = ContextStore()
      ..set('a', 1)
      ..set('b', 'two');
    expect(store.has('a'), isTrue);
    expect(store.has('c'), isFalse);
    expect(store.toJson(), {'a': 1, 'b': 'two'});
    expect(() => store.toJson()['c'] = 3, throwsUnsupportedError);
  });

  test('clear drops values and listeners', () {
    final store = ContextStore();
    var calls = 0;
    store.addListener('a', () => calls++);
    store.set('a', 1);
    expect(calls, 1);
    store.clear();
    expect(store.has('a'), isFalse);
    store.set('a', 2);
    expect(calls, 1);
  });
}
