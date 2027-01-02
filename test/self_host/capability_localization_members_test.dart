/// Pairs with `lib/src/self_host/capability_localization_members.dart`.
library;

import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_localization_members.dart';

/// Emits a probe class after [configure] runs on it.
String emit(void Function(ClassBuilder) configure) {
  final builder = ClassBuilder()..name = 'Probe';
  configure(builder);
  return builder.build().accept(DartEmitter()).toString();
}

/// The package root the tests run against (the documented `dart test`
/// invocation runs from the repo root).
String packageRoot() {
  final dir = Directory.current;
  if (File('${dir.path}/pubspec.yaml').existsSync()) return dir.path;
  var d = Directory(File(Platform.script.toFilePath()).parent.path);
  while (d.path != '/' && !File('${d.path}/pubspec.yaml').existsSync()) {
    d = d.parent;
  }
  return d.path;
}

/// Emits the MapI18nProvider members as a runnable class: the generated
/// members plus the `implements I18nService` clause the real factory adds.
String emitRuntimeProbeClass() {
  final builder = ClassBuilder()
    ..name = 'Probe'
    ..implements.add(refer('I18nService'));
  builder.configureMapI18n();
  return builder.build().accept(DartEmitter()).toString();
}

int _probeCounter = 0;

/// Runs the emitted probe in a subprocess against the real `zuraffa_core`
/// `I18nService` and returns its stdout.
Future<String> runRuntimeProbe() async {
  final root = packageRoot();
  final dir = Directory('$root/.issue2185_probe_${pid}_${_probeCounter++}')
    ..createSync(recursive: true);
  addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
  File('${dir.path}/probe.dart').writeAsStringSync(
    "import 'dart:async';\n"
    "import 'package:zuraffa_core/zuraffa_core.dart';\n\n"
    '${emitRuntimeProbeClass()}\n',
  );
  File('${dir.path}/driver.dart').writeAsStringSync(r'''
import 'probe.dart';

void main() {
  final p = Probe(
    {
      'Hi {user}, {secret}': 'Hi {user}, {secret}',
      'item.one': 'ONE',
      'item.few': 'FEW',
      'item.many': 'MANY',
      'item.other': 'OTHER',
    },
    activeLocale: 'ru',
  );
  final injectionTpl = 'Hi {user}, {secret}';
  final injectionSubs = {'user': '{secret}', 'secret': 'TOKEN'};
  final simpleTpl = 'Hi {name}';
  final simpleSubs = {'name': 'World'};
  final unknownTpl = '{unknown} x';
  final unknownSubs = {'other': '1'};
  final plain = 'plain text';
  final itemKey = 'item';
  print('injection=[${p.t(injectionTpl, injectionSubs)}]');
  print('simple=[${p.t(simpleTpl, simpleSubs)}]');
  final jsonBraceTpl = '{"name":"{name}"}';
  final jsonBraceSubs = {'name': 'World'};
  print('jsonBrace=[${p.t(jsonBraceTpl, jsonBraceSubs)}]');
  print('unknown=[${p.t(unknownTpl, unknownSubs)}]');
  print('noParams=[${p.t(plain)}]');
  print('plural2=[${p.plural(itemKey, 2)}]');
  print('plural5=[${p.plural(itemKey, 5)}]');
}
''');
  final result = await Process.run(Platform.resolvedExecutable, [
    'run',
    '${dir.path}/driver.dart',
  ], workingDirectory: root).timeout(const Duration(seconds: 120));
  expect(
    result.exitCode,
    0,
    reason: 'probe failed:\n${result.stdout}\n${result.stderr}',
  );
  return result.stdout as String;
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

  group('issue #2185 regressions', () {
    test('regression: _interpolate is single-pass, not sequential replaceAll (issue #2185)', () {
      final source = emit((b) => b.configureMapI18n());
      expect(source, contains('replaceAllMapped'));
      // The pattern was corrected by #2716: `\{([^{}]+)\}` must not consume a
      // preceding literal brace (issue #2716).
      expect(source, contains(r"RegExp(r'\{([^{}]+)\}')"));
      expect(
        source,
        isNot(contains(r"result = result.replaceAll('{${entry.key}}'")),
        reason: 'the sequential loop re-expands substituted values',
      );
    });

    test('regression: _pluralCategory delegates to I18nService.pluralCategoryFor (issue #2185)', () {
      final source = emit((b) => b.configureMapI18n());
      expect(
        source,
        contains('I18nService.pluralCategoryFor(activeLocale, count)'),
      );
      expect(
        source,
        isNot(contains("if (count == 1) return 'one';")),
        reason: 'the hardcoded English-only category must be gone',
      );
    });

    test(
      'regression: the five I18nService members carry @override (issue #2185)',
      () {
        final source = emit((b) => b.configureMapI18n());
        expect(source, contains('@override final String defaultLocale;'));
        expect(source, contains('@override List<String> get fallbackChain'));
        expect(source, contains('@override String? resolve(String key)'));
        expect(
          source,
          contains('@override String plural(String key, num count'),
        );
        expect(source, contains('@override Future<void> applyOverlay('));
      },
    );

    test(
      'regression: no double-interpolation injection (issue #2185)',
      () async {
        final out = await runRuntimeProbe();
        // The reported symptom: a param value that looks like a placeholder
        // must not be re-expanded by the substitution pass.
        expect(out, contains('injection=[Hi {secret}, TOKEN]'));
        // Negative controls: unaffected behavior is unchanged.
        expect(
          out,
          contains('simple=[Hi World]'),
        ); // simple substitution still works
        expect(
          out,
          contains('jsonBrace=[{"name":"World"}]'),
        ); // a literal brace before a placeholder is preserved (issue #2716)
        expect(
          out,
          contains('unknown=[{unknown} x]'),
        ); // unknown placeholder stays literal
        expect(out, contains('noParams=[plain text]')); // null params unchanged
      },
    );

    test('regression: plural delegates to the active locale CLDR category (issue #2185)', () async {
      final out = await runRuntimeProbe();
      // Russian: 2 is 'few', 5 is 'many' — the hardcoded English rule
      // returned 'other' for both.
      expect(out, contains('plural2=[FEW]'));
      expect(out, contains('plural5=[MANY]'));
    });
  });
}
