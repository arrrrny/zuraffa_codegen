import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/theme_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/theme/theme_plugin.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// `ThemePlugin` — the design-system theme emitter (ZCG-010 / issue #65).
///
/// The contract under test:
///
///  * `ZfaThemeSpec` is a `@ZorphyValue` abstract root of design tokens
///    (color / typography / spacing), so zorphy generates the concrete value
///    class from the annotation rather than a hand-maintained mirror.
///  * `ThemeService` is an `abstract interface class` with a reactive mode,
///    a high-contrast flag and a platform-brightness source, plus the two
///    providers the issue names: `SystemThemeProvider` (follows the platform)
///    and `OverrideThemeProvider` (an explicit mode it can clear).
///  * Both files are emitted through `package:code_builder` only — the bytes
///    are deterministic and parse as valid Dart.
void main() {
  const spec = ThemeSpec(
    tokens: [
      // Color tokens.
      PatternField(name: 'primary', type: 'int'),
      PatternField(name: 'background', type: 'int'),
      // Typography tokens.
      PatternField(name: 'fontFamily', type: 'String'),
      PatternField(name: 'fontSizeBody', type: 'double'),
      // Spacing tokens.
      PatternField(name: 'spacingSmall', type: 'double'),
      PatternField(name: 'spacingLarge', type: 'double'),
    ],
  );

  group('ThemePlugin — descriptor', () {
    test('provides the theme capability and depends on nothing', () {
      final plugin = ThemePlugin(spec: spec);
      expect(plugin.id, 'theme');
      // Exact, not `isNotEmpty`: the name is surfaced in the plugin catalog and
      // the capability report, and a non-empty check survives any single-character
      // edit to it (`+` -> `-` in the token list included).
      expect(
        plugin.name,
        'Theme plugin (ZfaThemeSpec tokens + reactive ThemeService)',
      );
      expect(plugin.provides, contains(Capability.theme));
      expect(plugin.dependsOn, isEmpty);
    });
  });

  group('ThemePlugin — ZfaThemeSpec value class', () {
    test('emits a @ZorphyValue abstract class of design tokens', () {
      final source = ThemePlugin(spec: spec).emitThemeSpec();

      expect(source, contains('@ZorphyValue()'));
      expect(source, contains('abstract class \$ZfaThemeSpec'));
      expect(source, contains('final int primary;'));
      expect(source, contains('final String fontFamily;'));
      expect(source, contains('final double spacingSmall;'));
      // The constructor forwards each token through a field formal.
      expect(source, contains('this.primary'));
      expect(
        source,
        contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
      );
      // The @ZorphyValue root's concrete sibling is generated into the
      // colocated part; without the directive the library has no part to
      // write it into and `ZfaThemeSpec` never exists.
      expect(source, contains("part 'zfa_theme_spec.zorphy.dart';"));
    });

    test('is deterministic — same spec, same bytes', () {
      expect(
        ThemePlugin(spec: spec).emitThemeSpec(),
        equals(ThemePlugin(spec: spec).emitThemeSpec()),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: ThemePlugin(spec: spec).emitThemeSpec()).errors,
        isEmpty,
      );
    });
  });

  group('ThemePlugin — ThemeService', () {
    test('emits an abstract interface ThemeService contract', () {
      final source = ThemePlugin(spec: spec).emitThemeService();

      expect(source, contains('abstract interface class ThemeService'));
      expect(source, contains('ZfaThemeSpec get spec;'));
      expect(source, contains('String get mode;'));
      expect(source, contains('bool get highContrast;'));
      expect(source, contains('Stream<String> get platformBrightness;'));
      expect(
        source,
        contains(
          'Result<void, AppFailure> setOverride(String mode, ZfaContext ctx);',
        ),
      );
      expect(
        source,
        contains('Result<void, AppFailure> clearOverride(ZfaContext ctx);'),
      );
    });

    test('emits System and Override providers implementing the service', () {
      final source = ThemePlugin(spec: spec).emitThemeProviders();

      expect(
        source,
        contains('final class SystemThemeProvider implements ThemeService'),
      );
      expect(
        source,
        contains('final class OverrideThemeProvider implements ThemeService'),
      );
      // System follows the injected platform-brightness source.
      expect(source, contains('this._platformBrightness'));
      // Override holds an explicit mode and clears it back to system.
      expect(source, contains('this._mode'));
      expect(source, contains("return 'system';"));

      // The docs are emitted surface, not commentary: the override provider
      // explains what it is for, and why its platform source is empty. Dropping
      // either `docs:` list leaves a provider nobody can tell apart from the
      // system one at the call site.
      expect(
        source,
        contains('Holds an explicit mode override and clears it back'),
      );
      expect(source, contains('the override provider has no platform source'));
    });

    test('Override provider round-trips setOverride -> clearOverride', () {
      final source = ThemePlugin(spec: spec).emitThemeProviders();

      // The override provider mutates `_mode` on setOverride and resets it to
      // 'system' on clearOverride — assert the mutation bodies so a regression
      // that drops either would fail here, not just the signatures.
      expect(source, contains('_mode = mode;'));
      expect(source, contains("_mode = 'system';"));
      // The system provider's overrides are intentional no-ops (empty bodies).
      expect(source, contains('Overrides are ignored by design'));
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: ThemePlugin(spec: spec).emitThemeService()).errors,
        isEmpty,
      );
    });
  });

  group('ThemePlugin — plan', () {
    test(
      'plans the spec under lib/src/theme and does not re-collapse the service',
      () async {
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final plan = await ThemePlugin(spec: spec).plan(generation);

        expect(
          plan.operations.map((o) => o.path),
          contains('lib/src/theme/zfa_theme_spec.dart'),
        );
        expect(
          plan.operations.map((o) => o.path),
          isNot(contains('lib/src/theme/theme_service.dart')),
          reason: 'the service moved to domain/services (issue 2158)',
        );
        expect(
          plan.operations.every((o) => !o.content!.contains('StringBuffer')),
          isTrue,
        );
      },
    );

    test('an empty token list still emits a valid value class', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await ThemePlugin(spec: const ThemeSpec()).plan(generation);
      final specSource = plan.operations
          .firstWhere((o) => o.path.endsWith('zfa_theme_spec.dart'))
          .content!;

      expect(specSource, contains('abstract class \$ZfaThemeSpec'));
      expect(parseString(content: specSource).errors, isEmpty);
    });
  });

  group('ThemePlugin — ZFA002/ZFA006-clean layout (issue 2158)', () {
    test('plans the service into domain/services and the providers into data/providers', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await ThemePlugin(spec: spec).plan(generation);

      expect(plan.operations.map((o) => o.path), [
        'lib/src/theme/zfa_theme_spec.dart',
        'lib/src/domain/services/theme_service.dart',
        'lib/src/data/providers/theme_providers.dart',
      ]);
    });

    test('every generated file carries the generated header', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await ThemePlugin(spec: spec).plan(generation);

      for (final op in plan.operations) {
        expect(
          op.content,
          startsWith('// GENERATED BY zuraffa_codegen — DO NOT EDIT'),
          reason: '${op.path} is emitted without the generated file header',
        );
      }
    });

    test('ThemeService overrides return Result and take ZfaContext last', () {
      final source = ThemePlugin(spec: spec).emitThemeService();

      expect(
        source,
        contains(
          'Result<void, AppFailure> setOverride(String mode, ZfaContext ctx);',
        ),
      );
      expect(
        source,
        contains('Result<void, AppFailure> clearOverride(ZfaContext ctx);'),
      );
    });

    test(
      'the providers are emitted as their own data/providers file',
      () async {
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final plan = await ThemePlugin(spec: spec).plan(generation);
        final providersOps = plan.operations
            .where((o) => o.path.endsWith('theme_providers.dart'))
            .toList();

        expect(
          providersOps,
          hasLength(1),
          reason: 'the plan must emit exactly one data/providers/theme_providers.dart',
        );
        final content = providersOps.single.content!;
        expect(
          content,
          contains('final class SystemThemeProvider implements ThemeService'),
        );
        expect(
          content,
          contains('final class OverrideThemeProvider implements ThemeService'),
        );
        expect(content, contains('Result<void, AppFailure> setOverride('));
      },
    );

    test('the emitted surface passes the BoundaryHygieneAuditor with no ZFA002/ZFA006', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await ThemePlugin(spec: spec).plan(generation);
      final auditor = BoundaryHygieneAuditor();
      final blocking = <String>[];
      for (final op in plan.operations) {
        for (final v in auditor.auditSource(
          source: op.content!,
          filePath: op.path,
        )) {
          if (v.rule.code == 'ZFA002' || v.rule.code == 'ZFA006') {
            blocking.add('${v.rule.code} ${v.path}:${v.line} ${v.message}');
          }
        }
      }
      expect(blocking, isEmpty, reason: blocking.join('\n'));
    });
  });
}
