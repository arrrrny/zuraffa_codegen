import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_lifecycle.dart';

void main() {
  group('ValidationResult', () {
    test('success is valid, carries no reasons and an optional message', () {
      final result = ValidationResult.success('all good');
      expect(result.isValid, isTrue);
      expect(result.reasons, isEmpty);
      expect(result.message, 'all good');
    });

    test('failure is invalid and keeps every reason in order', () {
      final result = ValidationResult.failure(['a', 'b'], 'two problems');
      expect(result.isValid, isFalse);
      expect(result.reasons, ['a', 'b']);
      expect(result.message, 'two problems');
    });

    test('failure reasons are unmodifiable', () {
      final result = ValidationResult.failure(['a']);
      expect(() => result.reasons.add('b'), throwsUnsupportedError);
    });

    test('merge concatenates reasons from both sides', () {
      final merged = ValidationResult.failure(['a'])
          .merge(ValidationResult.failure(['b', 'c']));
      expect(merged.isValid, isFalse);
      expect(merged.reasons, ['a', 'b', 'c']);
    });

    test('merge of two successes stays a success', () {
      final merged = ValidationResult.success().merge(
        ValidationResult.success(),
      );
      expect(merged.isValid, isTrue);
      expect(merged.reasons, isEmpty);
    });

    test('merge keeps the first non-null summary, else the other', () {
      expect(
        ValidationResult.success('first')
            .merge(ValidationResult.success('second'))
            .message,
        'first',
      );
      expect(
        ValidationResult.success()
            .merge(ValidationResult.success('second'))
            .message,
        'second',
      );
    });

    test('a success merged with a failure is a failure', () {
      final merged = ValidationResult.success('ok')
          .merge(ValidationResult.failure(['bad']));
      expect(merged.isValid, isFalse);
      expect(merged.reasons, ['bad']);
    });

    test('an empty-reason failure merged with a success stays a failure', () {
      final merged = ValidationResult.failure(
        const [],
        'bad config',
      ).merge(ValidationResult.success());
      expect(merged.isValid, isFalse);
      expect(merged.message, 'bad config');
    });

    test('a failure merged with an empty-reason success stays a failure', () {
      final merged = ValidationResult.success().merge(
        ValidationResult.failure(const [], 'bad config'),
      );
      expect(merged.isValid, isFalse);
      expect(merged.message, 'bad config');
    });

    test('PluginLifecycleStage carries the four lifecycle stops', () {
      expect(PluginLifecycleStage.values, [
        PluginLifecycleStage.validate,
        PluginLifecycleStage.plan,
        PluginLifecycleStage.generate,
        PluginLifecycleStage.verify,
      ]);
    });
  });
}
