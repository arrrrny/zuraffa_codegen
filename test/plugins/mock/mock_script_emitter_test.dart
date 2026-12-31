import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_script_emitter.dart';

/// The shared `MockScript` driver is one artifact per run, emitted by
/// [MockScriptEmitter]; these pin the library it emits and its determinism.
String _source(Library library) => CodeBuilderFactory.emit(library);

void main() {
  group('MockScriptEmitter', () {
    test('path is the shared driver artifact every fake imports', () {
      expect(MockScriptEmitter.path, 'lib/src/testing/mock_script.dart');
    });

    test('driverLibrary emits the whole driver surface', () {
      final source = _source(MockScriptEmitter.driverLibrary());

      expect(source, contains('sealed class MockStep<T>'));
      expect(source, contains('final class MockReturn<T>'));
      expect(source, contains('final class MockThrow<T>'));
      expect(source, contains('final class MockScript<T>'));
      expect(source, contains('final class MockCall'));
      expect(source, contains('final class MockCallLog'));
      expect(source, contains('final class MockScenarioDriver'));
    });

    test('driverLibrary imports the kernel core and testing libraries', () {
      final source = _source(MockScriptEmitter.driverLibrary());

      expect(
        source,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(source, contains("import 'package:zuraffa_core/testing.dart';"));
    });

    test('driverLibrary answers replay exhaustion as a typed AppFailure', () {
      final source = _source(MockScriptEmitter.driverLibrary());

      expect(source, contains("code: 'port.replayExhausted'"));
      expect(source, contains('replay consumed'));
    });

    test(
      'driverLibrary routes every MockScenarioPolicy to its failure code',
      () {
        final source = _source(MockScriptEmitter.driverLibrary());

        for (final policy in [
          'happyPath',
          'empty',
          'failure',
          'timeout',
          'cancelled',
        ]) {
          expect(source, contains('MockScenarioPolicy.$policy'));
        }
        expect(source, contains("code: 'port.unavailable'"));
        expect(source, contains("code: 'port.timeout'"));
        expect(source, contains("code: 'port.cancelled'"));
      },
    );

    test('driverLibrary is byte-identical across emitter instances', () {
      expect(
        _source(MockScriptEmitter.driverLibrary()),
        _source(MockScriptEmitter.driverLibrary()),
      );
    });

    test('driverLibrary emits the synchronous runSync beside run', () {
      final source = _source(MockScriptEmitter.driverLibrary());

      // Sync scripted port methods need a policy-routing path that returns the
      // value directly instead of a Future; without it they would bypass the
      // driver (issue #2151).
      expect(source, contains('runSync'));
      expect(source, contains('T runSync<T>'));
      expect(source, contains("code: 'port.unavailable'"));
    });
  });
}
