import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

void main() {
  group('ZfaMisuseError', () {
    test('carries the message and a mandatory fix hint', () {
      const error = ZfaMisuseError(
        'plugin "x" is already registered',
        fixHint: 'register each plugin id once',
      );
      expect(error.message, 'plugin "x" is already registered');
      expect(error.fixHint, 'register each plugin id once');
    });

    test('toString renders the fix line an agent can parse', () {
      const error = ZfaMisuseError('bad state', fixHint: 'call init first');
      expect(error.toString(), contains('--> fix: call init first'));
      expect(error.toString(), contains('bad state'));
    });

    test('is an Exception', () {
      const error = ZfaMisuseError('boom', fixHint: 'do the thing');
      expect(error, isA<Exception>());
    });
  });
}
