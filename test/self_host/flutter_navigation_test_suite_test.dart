import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_suite.dart';

/// The root navigation test suite emitted into zuraffa_flutter
/// (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(navigationTestLibrary());

  group('navigationTestLibrary', () {
    test('emits main, the tab widgets and both suite halves', () {
      final source = emit();
      expect(source, contains('void main() {'));
      expect(source, contains("group('ZfaRoutePattern'"));
      expect(source, contains("group('ZfaRouterDelegate'"));
      expect(source, contains('final class _Refresh'));
      expect(source, contains('final class _Counter'));
      expect(
        source,
        contains(
          "testWidgets('the tab shell keeps each tab alive across switches'",
        ),
      );
    });

    test('parses clean', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });
}
