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
      expect(source, contains('Map<String, String> messages'));
      expect(source, contains('_messages = <String, String>{...messages}'));
      expect(source, contains('final String activeLocale'));
      expect(source, contains('final String defaultLocale'));
      expect(source, contains('get fallbackChain'));
      expect(source, contains('get overlayUpdates'));
      expect(source, contains('String t(String key'));
      expect(source, contains('String? resolve(String key)'));
      expect(source, contains('String plural(String key, num count'));
      expect(source, contains('Future<void> applyOverlay('));
    });

    test('MapI18nProvider takes activeLocale/defaultLocale, defaults both to en, keeps single-arg calls', () {
      final source = emit((b) => b.configureMapI18n());
      expect(source, contains("activeLocale = 'en'"));
      expect(source, contains("defaultLocale = 'en'"));
      expect(source, contains('Map<String, String> messages'));
      expect(source, contains('final String activeLocale'));
      expect(source, contains('final String defaultLocale'));
      expect(source, contains('_messages = <String, String>{...messages}'));
    });

    test('fallbackChain delegates to I18nService.fallbackChainFor with no inline duplicate', () {
      final source = emit((b) => b.configureMapI18n());
      expect(source, contains('I18nService.fallbackChainFor('));
      expect(source, contains('defaultLocale: defaultLocale'));
      expect(source, isNot(contains('final subtags = activeLocale.split')));
      expect(source, isNot(contains('8.0.0-dev.41')));
    });

    test('close() closes _overlayUpdates and applyOverlay guards a closed controller', () {
      final source = emit((b) => b.configureMapI18n());
      expect(source, contains('Future<void> close()'));
      expect(source, contains('_overlayUpdates.close()'));
      expect(source, contains('!_overlayUpdates.isClosed'));
      expect(
        source,
        contains('/// Closes the [overlayUpdates] broadcast stream.'),
      );
    });
  });
}
