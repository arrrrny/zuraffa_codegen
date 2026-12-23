import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_script_emitter.dart';

/// The shared driver is one artifact per run, so its shape is pinned here:
/// the sealed cassette, the script that consumes it, the call log and the
/// scenario policy every port fake replays through.
String _source() => CodeBuilderFactory.emit(MockScriptEmitter.driverLibrary());

/// The source with every run of whitespace collapsed to one space, so an
/// assertion names the emitted declaration without pinning dart_style's
/// wrapping.
String _flat(String source) => source.replaceAll(RegExp(r'\s+'), ' ');

void main() {
  group('MockScriptEmitter', () {
    test('writes the shared testing artifact', () {
      expect(MockScriptEmitter.path, 'lib/src/testing/mock_script.dart');
      expect(MockScriptEmitter.path, isNot(contains('data/datasources')));
    });

    test('imports the kernel and its testing surface', () {
      final source = _source();

      expect(
        source,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(source, contains("import 'package:zuraffa_core/testing.dart';"));
    });

    test('emits the sealed cassette and its two steps', () {
      final source = _source();

      expect(source, contains('sealed class MockStep<T>'));
      expect(source, contains('const MockStep();'));
      expect(source, contains('final class MockReturn<T> extends MockStep<T>'));
      expect(source, contains('const MockReturn(this.value);'));
      expect(source, contains('final class MockThrow<T> extends MockStep<T>'));
      expect(source, contains('const MockThrow(this.failure);'));
      expect(source, contains('final AppFailure failure;'));
    });

    test('the script consumes a defensive copy and rewinds', () {
      final flat = _flat(_source());

      expect(
        flat,
        contains(
          'MockScript({required this.port, required List<MockStep<T>> steps}) '
          ': _steps = List<MockStep<T>>.of(steps);',
        ),
      );
      expect(flat, contains('int get consumed => _consumed;'));
      expect(
        flat,
        contains('bool get isExhausted => _consumed >= _steps.length;'),
      );
      expect(flat, contains('_consumed = 0;'));
      // An exhausted replay is a typed failure step, never a range error.
      expect(flat, contains("code: 'port.replayExhausted'"));
      expect(flat, contains('return _steps[_consumed++];'));
    });

    test('the call log is read-only and records one call', () {
      final flat = _flat(_source());

      expect(
        flat,
        contains(
          'List<MockCall> get calls => List<MockCall>.unmodifiable(_calls);',
        ),
      );
      expect(flat, contains('int get length => _calls.length;'));
      expect(flat, contains('MockCall get last => _calls.last;'));
      expect(flat, contains('void add(MockCall call) { _calls.add(call); }'));
      expect(
        flat,
        contains("String toString() => '\$port.\$operation(\$arguments)';"),
      );
    });

    test('every scenario policy is answered', () {
      final source = _source();

      for (final policy in [
        'happyPath',
        'empty',
        'failure',
        'timeout',
        'cancelled',
      ]) {
        expect(source, contains('MockScenarioPolicy.$policy'));
      }
      // `empty` falls back to the nominal answer, never to a null.
      expect(_flat(source), contains('return onEmpty?.call() ?? nominal();'));
    });
  });
}
