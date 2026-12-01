import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/composite_scaffolder.dart';

/// Mirror test for `composite_scaffolder.dart` (TDD pairing, ZCG-010).
void main() {
  group('CompositeScaffolder', () {
    test('emits a deterministic composite surface of child contracts', () {
      final source = CompositeScaffolder(
        name: 'LoginSurface',
        children: const ['zfa.button', 'zfa.input'],
      ).emit();
      expect(source, contains('class LoginSurface'));
      expect(source, contains("'zfa.button'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('provides the ui capability', () {
      final scaffolder = CompositeScaffolder(name: 'S', children: const []);
      expect(scaffolder.id, 'skin.composite');
      expect(scaffolder.provides, contains(Capability.ui));
    });
  });
}
