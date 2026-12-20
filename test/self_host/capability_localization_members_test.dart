/// Pairs with `lib/src/self_host/capability_localization_members.dart`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_localization_members.dart';

/// Emits a probe class after [configure] runs on it.
String emit(void Function(ClassBuilder) configure) {
  final builder = ClassBuilder()..name = 'Probe';
  configure(builder);
  return builder.build().accept(DartEmitter()).toString();
}

void main() {
  group('CapabilityLocalizationMembers', () {
    test('mapI18n implements the full I18nService contract', () {
      final source = emit((b) => b.configureMapI18n());
      expect(source, contains('final Map<String, String> _messages;'));
      expect(
        source,
        contains(
          'final StreamController<Map<String, String>> _overlayUpdates =',
        ),
      );
      expect(source, contains('Probe(Map<String, String> messages)'));
      expect(source, contains('_messages = <String, String>{...messages}'));
      expect(source, contains('get activeLocale'));
      expect(source, contains('get defaultLocale'));
      expect(source, contains('get fallbackChain'));
      expect(source, contains('get overlayUpdates'));
      expect(source, contains('String t(String key'));
      expect(source, contains('String? resolve(String key)'));
      expect(source, contains('String plural(String key, num count'));
      expect(source, contains('Future<void> applyOverlay('));
    });
  });
}
