import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

/// `BoundaryHygieneAuditor` — the additive hygiene family
/// (`action_plan/41.md`).
///
/// These rules extend the auditor WITHOUT renumbering the existing
/// `ZFA001`–`ZFA009` family, whose meanings are pinned by
/// `boundary_hygiene_auditor_test.dart` and
/// `boundary_hygiene_auditor_zfa009_test.dart`:
///
///  * `ZFA000` — Dart syntax / parse errors.
///  * `ZFA011` — no `dynamic` type annotations.
///  * `ZFA012` — no legacy `fromJson` / `toJson` members, calls or named
///    constructors.
///  * `ZFA013` — no `HiveCePersistenceDescriptor` references or
///    `ZfaPersistenceDescriptor.hiveCe(...)` calls.
///  * `ZFA014` — no `// ignore:` / `// ignore_for_file:` lint suppressions.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_boundary_additive_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes [content] at [relPath] under the temp root, creating parents.
  File write(String relPath, String content) {
    final file = File('${root.path}/$relPath');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
    return file;
  }

  List<BoundaryViolation> audit() =>
      BoundaryHygieneAuditor(root: root.path).audit();

  /// The additive rules of one in-memory [source], through the single-source
  /// seam a generator runs over its own emitted output.
  List<BoundaryViolation> auditSource(String source) => BoundaryHygieneAuditor()
      .auditSource(source: source, filePath: 'lib/src/probe.dart');

  group('the rule registry is additive', () {
    test('every additive rule has a unique, unused-before code', () {
      final codes = BoundaryRule.values.map((rule) => rule.code).toList();
      expect(codes.toSet(), hasLength(codes.length));

      const additive = <String, String>{
        'ZFA000': 'syntaxError',
        'ZFA011': 'noDynamic',
        'ZFA012': 'noLegacyJson',
        'ZFA013': 'noHivePersistence',
        'ZFA014': 'noLintSuppression',
      };
      for (final entry in additive.entries) {
        expect(
          codes,
          contains(entry.key),
          reason: '${entry.key} (${entry.value}) must be registered',
        );
      }
    });

    test('ZFA001-ZFA009 keep their pre-existing meanings', () {
      // The stable wire tokens the existing suites and `zfa proof check`
      // consumers already match on. Reordering or renumbering any of these
      // silently changes what a committed baseline says.
      expect(BoundaryRule.crudAxis.code, 'ZFA001');
      expect(BoundaryRule.behavioralAxis.code, 'ZFA002');
      expect(BoundaryRule.noImpl.code, 'ZFA003');
      expect(BoundaryRule.purity.code, 'ZFA004');
      expect(BoundaryRule.dependencyInversion.code, 'ZFA005');
      expect(BoundaryRule.trustedBoundary.code, 'ZFA006');
      expect(BoundaryRule.noBoolFlags.code, 'ZFA007');
      expect(BoundaryRule.contractSkew.code, 'ZFA008');
      expect(BoundaryRule.durableTaskIdentity.code, 'ZFA009');
    });

    test('every additive rule is a strict error, never a warning', () {
      for (final rule in const <BoundaryRule>[
        BoundaryRule.syntaxError,
        BoundaryRule.noDynamic,
        BoundaryRule.noLegacyJson,
        BoundaryRule.noHivePersistence,
        BoundaryRule.noLintSuppression,
      ]) {
        for (final strict in <bool>[false, true]) {
          final diagnostic = BoundaryViolation(
            rule: rule,
            path: 'lib/src/probe.dart',
            message: 'probe',
          ).toDiagnostic(strict: strict);
          expect(
            diagnostic.severity,
            ProofSeverity.error,
            reason: '${rule.code} must be an error (strict: $strict)',
          );
        }
      }
    });

    test('every additive fix hint names the real Zorphy codec API', () {
      // `.getOrThrow()` is the real boundary accessor on zorphy 3.0.3; the
      // oracle text's `.valueOrThrow` does not exist and would send a user
      // to a compile error.
      const fixHints = <BoundaryRule>[
        BoundaryRule.syntaxError,
        BoundaryRule.noDynamic,
        BoundaryRule.noLegacyJson,
        BoundaryRule.noHivePersistence,
        BoundaryRule.noLintSuppression,
      ];
      for (final rule in fixHints) {
        expect(rule.fixHint, isNotEmpty, reason: '${rule.code} needs a hint');
        expect(
          rule.fixHint,
          isNot(contains('valueOrThrow')),
          reason:
              '${rule.code} must not reference the non-existent '
              'valueOrThrow',
        );
      }
      expect(BoundaryRule.noDynamic.fixHint, contains('Object?'));
      expect(BoundaryRule.noDynamic.fixHint, contains('ZorphyWireMode.strict'));
      expect(BoundaryRule.noDynamic.fixHint, contains('getOrThrow()'));
      expect(BoundaryRule.noLegacyJson.fixHint, contains('toWire()'));
      expect(
        BoundaryRule.noHivePersistence.fixHint,
        contains('ZfaPersistenceDescriptor.sqlite('),
      );
      expect(BoundaryRule.noLintSuppression.fixHint, contains('remove'));
    });
  });

  group('ZFA000 — Dart syntax / parse errors', () {
    test('a file that does not parse is reported with its exact location', () {
      write('lib/broken.dart', 'final class Broken {\n  x = ;\n}\n');

      final violations = audit();
      final syntax = violations.where((v) => v.code == 'ZFA000');

      expect(syntax, isNotEmpty);
      for (final violation in syntax) {
        expect(violation.path, 'lib/broken.dart');
        expect(violation.message, startsWith('Dart syntax error:'));
        expect(violation.line, greaterThan(0));
        expect(violation.column, greaterThan(0));
        expect(violation.reportLine, contains('--> fix:'));
      }
    });

    test('a syntactically valid file yields no ZFA000', () {
      write('lib/ok.dart', 'final class Ok {\n  const Ok();\n}\n');

      expect(audit().where((v) => v.code == 'ZFA000'), isEmpty);
    });

    test('the single-source seam reports parse errors too', () {
      final violations = auditSource('void f( {}');

      expect(violations.map((v) => v.code), contains('ZFA000'));
    });

    test('a parse error fails a strict proof run', () async {
      write('lib/broken.dart', 'class {\n');

      final report = await ProofChainRunner(root: root.path)
          .runReport(projectRoot: root.path, strict: true);

      expect(report.passed, isFalse);
      expect(report.diagnostics.map((d) => d.code), contains('ZFA000'));
    });
  });

  group('ZFA011 — no dynamic', () {
    test('a dynamic parameter is rejected', () {
      final violations = auditSource('void f(dynamic x) {}\n');

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA011');
      expect(violations.single.message, contains('dynamic'));
      expect(violations.single.line, 1);
    });

    test('Map<String, dynamic> is rejected and named as such', () {
      final violations = auditSource(
        'final class Probe {\n'
        '  final Map<String, dynamic> payload;\n'
        '  const Probe(this.payload);\n'
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA011');
      expect(violations.single.message, contains('Map<String, dynamic>'));
      // The offending token is the `dynamic` on line 2, not the `Map`.
      expect(violations.single.line, 2);
    });

    test('a bare dynamic-typed declaration is rejected', () {
      final violations = auditSource('void main() {\n  dynamic x = 1;\n}\n');

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA011');
      expect(violations.single.line, 2);
    });

    test('each dynamic annotation is reported separately', () {
      final violations = auditSource(
        'void f(dynamic a, Map<String, dynamic> b) {}\n',
      );

      expect(violations, hasLength(2));
      expect(violations.every((v) => v.code == 'ZFA011'), isTrue);
    });

    test('Object? passes', () {
      final violations = auditSource(
        'void f(Object? a, Map<String, Object?> b) {}\n',
      );

      expect(violations.where((v) => v.code == 'ZFA011'), isEmpty);
    });

    test('the word dynamic inside an identifier or string is not a type', () {
      final violations = auditSource(
        "final dynamicName = 'dynamic';\n"
        'final dynamicConfig = <String, Object?>{};\n',
      );

      expect(violations.where((v) => v.code == 'ZFA011'), isEmpty);
    });
  });

  group('ZFA012 — no legacy fromJson / toJson', () {
    test('a fromJson factory constructor is rejected', () {
      final violations = auditSource(
        'final class Order {\n'
        '  const Order();\n'
        '  factory Order.fromJson(Map<String, Object?> json) => const Order();\n'
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA012');
      expect(violations.single.message, contains('constructor'));
      expect(violations.single.line, 3);
    });

    test('a toJson method declaration is rejected', () {
      final violations = auditSource(
        'final class Order {\n'
        '  const Order();\n'
        '  Map<String, Object?> toJson() => const <String, Object?>{};\n'
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA012');
      expect(violations.single.message, contains('method'));
      expect(violations.single.line, 3);
    });

    test('a .fromJson(...) invocation is rejected', () {
      final violations = auditSource(
        'void f(Map<String, Object?> json) {\n'
        '  final order = Order.fromJson(json);\n'
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA012');
      expect(violations.single.message, contains('call'));
      expect(violations.single.line, 2);
    });

    test('a .toJson() invocation is rejected', () {
      final violations = auditSource(
        'void f(Order order) {\n'
        '  final json = order.toJson();\n'
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA012');
      expect(violations.single.line, 2);
    });

    test('a const SomeType.fromJson(...) creation is rejected', () {
      final violations = auditSource(
        'void f() {\n'
        "  final order = const Order.fromJson(<String, Object?>{'id': '1'});\n"
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA012');
      expect(violations.single.line, 2);
    });

    test('strict Zorphy codecs pass', () {
      final violations = auditSource(
        'void f(Map<String, Object?> wire) {\n'
        '  final order = Order.fromWire(wire, mode: ZorphyWireMode.strict)\n'
        '      .getOrThrow();\n'
        '  final back = order.toWire();\n'
        '}\n',
      );

      expect(violations.where((v) => v.code == 'ZFA012'), isEmpty);
    });

    test('similarly named members are not flagged', () {
      final violations = auditSource(
        'final class Order {\n'
        '  const Order();\n'
        '  Order fromJsonLike(Object? x) => this;\n'
        '  Object? toJsonish() => null;\n'
        '}\n',
      );

      expect(violations.where((v) => v.code == 'ZFA012'), isEmpty);
    });
  });

  group('ZFA013 — HiveCe is permanently out of scope', () {
    test('a HiveCePersistenceDescriptor type reference is rejected', () {
      final violations = auditSource(
        'void f(HiveCePersistenceDescriptor descriptor) {}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA013');
      expect(
        violations.single.message,
        contains('HiveCePersistenceDescriptor'),
      );
      expect(violations.single.line, 1);
    });

    test('a HiveCePersistenceDescriptor construction is rejected', () {
      final violations = auditSource(
        'void f() {\n'
        '  final d = HiveCePersistenceDescriptor(boxName: "orders");\n'
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA013');
      expect(violations.single.line, 2);
    });

    test('a ZfaPersistenceDescriptor.hiveCe(...) call is rejected', () {
      final violations = auditSource(
        'void f() {\n'
        '  final d = ZfaPersistenceDescriptor.hiveCe(boxName: "orders");\n'
        '}\n',
      );

      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA013');
      expect(violations.single.message, contains('hiveCe'));
      // Located at the START of the whole `ZfaPersistenceDescriptor.hiveCe`
      // expression (the type), not at the trailing `.hiveCe` token: the
      // offending construct is the descriptor construction as a whole, and
      // the type is what the reader must replace.
      expect(violations.single.line, 2);
      expect(violations.single.column, 13);
    });

    test('additive findings carry the exact source coordinates', () {
      // Pins the coordinates the additive rules report, so a change to how a
      // finding is located is a deliberate one. The positions are the first
      // character of the offending token.
      final dynamic = auditSource(
        'final class BadWireBoundary {\n'
        '  final Map<String, dynamic> payload;\n'
        '  const BadWireBoundary(this.payload);\n'
        '\n'
        '  dynamic transform(List<dynamic> items) => items;\n'
        '}\n',
      );
      expect(dynamic.map((v) => '${v.code}@${v.line}:${v.column}').toList(), [
        'ZFA011@2:21',
        'ZFA011@5:3',
        'ZFA011@5:26',
      ]);

      final legacyJson = auditSource(
        'final class LegacyOrderDto {\n'
        '  final String id;\n'
        '  const LegacyOrderDto(this.id);\n'
        '\n'
        '  factory LegacyOrderDto.fromJson(Map<String, Object?> json) =>\n'
        '      LegacyOrderDto(json[\'id\']! as String);\n'
        '\n'
        '  Map<String, Object?> toJson() => <String, Object?>{\'id\': id};\n'
        '}\n'
        'Map<String, Object?> roundTrip(Map<String, Object?> raw) {\n'
        '  final dto = LegacyOrderDto.fromJson(raw);\n'
        '  return dto.toJson();\n'
        '}\n',
      );
      expect(
        legacyJson.map((v) => '${v.code}@${v.line}:${v.column}').toList(),
        ['ZFA012@5:26', 'ZFA012@8:24', 'ZFA012@11:30', 'ZFA012@12:14'],
      );

      final hive = auditSource(
        'import \'package:zuraffa_core/durable.dart\';\n'
        '\n'
        'Object configurePersistence(\n'
        '  HiveCePersistenceDescriptor? overrideDescriptor,\n'
        ') {\n'
        '  if (overrideDescriptor != null) {\n'
        '    return overrideDescriptor;\n'
        '  }\n'
        "  final direct = HiveCePersistenceDescriptor(boxName: 'tasks');\n"
        '  return direct;\n'
        '}\n',
      );
      // Parameter type, then the bare construction — each on its own token.
      expect(hive.map((v) => '${v.code}@${v.line}:${v.column}').toList(), [
        'ZFA013@4:3',
        'ZFA013@9:18',
      ]);

      final suppressions = auditSource(
        '// ignore_for_file: unused_local_variable\n'
        'final class S {\n'
        '  // ignore: unnecessary_this\n'
        '  final String name;\n'
        '  const S(this.name);\n'
        '}\n',
      );
      expect(
        suppressions.map((v) => '${v.code}@${v.line}:${v.column}').toList(),
        ['ZFA014@1:1', 'ZFA014@3:3'],
      );
    });

    test('the sealed in-memory, sqlite and fileWal descriptors pass', () {
      final violations = auditSource(
        'void f() {\n'
        '  const a = ZfaPersistenceDescriptor.inMemory();\n'
        '  const b = ZfaPersistenceDescriptor.sqlite();\n'
        '  const c = ZfaPersistenceDescriptor.fileWal(\n'
        '    directoryPath: "/tmp/wal",\n'
        '  );\n'
        '  const InMemoryPersistenceDescriptor();\n'
        '  const SqlitePersistenceDescriptor();\n'
        '  const FileWalPersistenceDescriptor(directoryPath: "/tmp/wal");\n'
        '}\n',
      );

      expect(violations.where((v) => v.code == 'ZFA013'), isEmpty);
    });

    test('an unrelated hiveCe-named member on another type is not flagged', () {
      final violations = auditSource(
        'void f(Config config) {\n'
        '  final d = config.hiveCe();\n'
        '}\n',
      );

      expect(violations.where((v) => v.code == 'ZFA013'), isEmpty);
    });
  });

  group('ZFA014 — no lint suppression comments', () {
    test('an ignore comment is rejected with the suppressed code named', () {
      final violations = auditSource(
        '// ignore: avoid_dynamic_calls\n'
        'void f(dynamic x) {}\n',
      );

      final suppression = violations.where((v) => v.code == 'ZFA014');

      expect(suppression, hasLength(1));
      expect(suppression.single.message, contains('ignore'));
      expect(suppression.single.message, contains('avoid_dynamic_calls'));
      expect(suppression.single.line, 1);
      // The `dynamic` on line 2 is still reported: a suppression never hides
      // a rule violation from the auditor.
      expect(violations.where((v) => v.code == 'ZFA011'), hasLength(1));
    });

    test('an ignore_for_file comment is rejected', () {
      final violations = auditSource(
        '// ignore_for_file: avoid_print\n'
        'void f() {\n'
        '  print(1);\n'
        '}\n',
      );

      final suppression = violations.where((v) => v.code == 'ZFA014');

      expect(suppression, hasLength(1));
      expect(suppression.single.message, contains('ignore_for_file'));
      expect(suppression.single.line, 1);
    });

    test('a trailing ignore comment is located on its own line', () {
      final violations = auditSource(
        'void f() {\n'
        '  final x = 1; // ignore: unused_local_variable\n'
        '}\n',
      );

      final suppression = violations.where((v) => v.code == 'ZFA014');

      expect(suppression, hasLength(1));
      expect(suppression.single.line, 2);
      expect(suppression.single.column, greaterThan(1));
    });

    test('an unrelated comment is not a suppression', () {
      final violations = auditSource(
        '// This file intentionally ignores nothing; see the docs.\n'
        '// ignore-list: kept for readers\n'
        'void f() {}\n',
      );

      expect(violations.where((v) => v.code == 'ZFA014'), isEmpty);
    });

    test('a doc comment mentioning ignore is not a suppression', () {
      final violations = auditSource(
        '/// Whether to ignore cached values.\n'
        'void f() {}\n',
      );

      expect(violations.where((v) => v.code == 'ZFA014'), isEmpty);
    });
  });

  group('ZFA014 floor-compat exemption (#2669)', () {
    /// A tree whose pubspec declares `xml` with [xmlConstraint], carrying one
    /// hand-written source with a single suppression. The exemption is a
    /// tree-level property (the xml floor), so it needs a real root — the
    /// source-only seam has no pubspec and stays strict.
    List<BoundaryViolation> auditTree(String xmlConstraint, String source) {
      write(
        'pubspec.yaml',
        'name: floor_compat_probe\n'
            'environment:\n'
            '  sdk: ^3.0.0\n'
            'dependencies:\n'
            "  xml: '$xmlConstraint'\n",
      );
      write('lib/src/probe.dart', source);
      return audit().where((v) => v.code == 'ZFA014').toList();
    }

    test(
      'exempts // ignore: deprecated_member_use when the xml floor is < 7.4',
      () {
        final suppressions = auditTree(
          '>=6.6.1 <8.0.0',
          '// ignore: deprecated_member_use\n'
              'final class XmlBuilderCompat {\n'
              '  void build() {}\n'
              '}\n',
        );
        expect(
          suppressions,
          isEmpty,
          reason:
              'a deprecated_member_use ignore is necessary when the tree '
              'still compiles against xml < 7.4 (XmlNodeBuilder absent)',
        );
      },
    );

    test('exempts a file-level ignore_for_file: deprecated_member_use on an '
        'xml floor < 7.4', () {
      final suppressions = auditTree(
        '^6.6.1',
        '// ignore_for_file: deprecated_member_use\n'
            'final class XmlBuilderCompat {}\n',
      );
      expect(suppressions, isEmpty);
    });

    test(
      'still reports a non-floor-compat suppression on an xml floor < 7.4',
      () {
        final suppressions = auditTree(
          '>=6.6.1 <8.0.0',
          '// ignore: avoid_print\n'
              'final class Probe {}\n',
        );
        expect(suppressions, hasLength(1));
        expect(suppressions.single.message, contains('avoid_print'));
      },
    );

    test(
      'still reports deprecated_member_use when the xml floor is >= 7.4',
      () {
        final suppressions = auditTree(
          '^7.4.0',
          '// ignore: deprecated_member_use\n'
              'final class Probe {}\n',
        );
        expect(suppressions, hasLength(1));
        expect(suppressions.single.message, contains('deprecated_member_use'));
      },
    );

    test('still reports a mixed suppression that names more than '
        'deprecated_member_use on an xml floor < 7.4', () {
      final suppressions = auditTree(
        '>=6.6.1 <8.0.0',
        '// ignore: deprecated_member_use, avoid_print\n'
            'final class Probe {}\n',
      );
      expect(suppressions, hasLength(1));
    });

    test('the source-only seam stays strict (no tree, no floor)', () {
      final violations = BoundaryHygieneAuditor().auditSource(
        source: '// ignore: deprecated_member_use\nfinal class Probe {}\n',
        filePath: 'lib/src/probe.dart',
      );
      expect(
        violations.where((v) => v.code == 'ZFA014'),
        hasLength(1),
        reason:
            'a source-only auditor has no pubspec floor, so it stays strict',
      );
    });
  });

  group('builder output (#1246)', () {
    // The same content, byte for byte: a file-level suppression, a `dynamic`
    // annotation and a legacy `toJson`. In a hand-written file every one is an
    // unproven claim; in builder output the consumer cannot edit the file, so
    // none of them is actionable there.
    const probeBody =
        '// ignore_for_file: type=lint, unused_element\n'
        'final class Probe {\n'
        '  final Map<String, dynamic> payload;\n'
        '  const Probe(this.payload);\n'
        '  Map<String, Object?> toJson() => payload;\n'
        '}\n';

    const additiveCodes = <String>{'ZFA011', 'ZFA012', 'ZFA014'};

    List<BoundaryViolation> auditAt(String filePath, String source) =>
        BoundaryHygieneAuditor().auditSource(
          source: source,
          filePath: filePath,
        );

    test('the same content is reported in a hand-written file', () {
      final violations = auditAt('lib/src/i18n/strings.dart', probeBody);

      expect(violations.map((v) => v.code).toSet(), containsAll(additiveCodes));
    });

    for (final generated in const <String>[
      'lib/src/i18n/strings_en.g.dart',
      'lib/src/theme/components/button.g.theme.dart',
      'lib/src/models/order.zorphy.dart',
    ]) {
      for (final header in const <String>[
        '// GENERATED CODE - DO NOT MODIFY BY HAND',
        '// Generated file. Do not edit.',
      ]) {
        test('not reported in $generated carrying `$header`', () {
          final violations = auditAt(generated, '$header\n$probeBody');

          expect(
            violations.where((v) => additiveCodes.contains(v.code)),
            isEmpty,
          );
        });
      }
    }

    test('a hand-written file carrying a generated header is still audited', () {
      // The file NAME is half the signal: a header alone must not silence the
      // audit, the same reasoning that keeps a bare `// GENERATED` marker from
      // exempting a file.
      final violations = auditAt(
        'lib/src/i18n/strings.dart',
        '// GENERATED CODE - DO NOT MODIFY BY HAND\n$probeBody',
      );

      expect(violations.map((v) => v.code), containsAll(additiveCodes));
    });

    test('a generated file name without a provenance header is audited', () {
      final violations = auditAt('lib/src/i18n/strings_en.g.dart', probeBody);

      expect(violations.map((v) => v.code), containsAll(additiveCodes));
    });

    test('ZFA013 still applies in builder output', () {
      final violations = auditAt(
        'lib/src/i18n/strings_en.g.dart',
        '// GENERATED CODE - DO NOT MODIFY BY HAND\n'
            'const descriptor = ZfaPersistenceDescriptor.hiveCe();\n',
      );

      expect(violations.map((v) => v.code), contains('ZFA013'));
    });
  });

  group('the tree audit surfaces every additive rule', () {
    test('a temp tree is audited with repo-relative paths', () async {
      write(
        'lib/src/data/datasources/order_datasource.dart',
        '// ignore_for_file: type=lint\n'
            'final class OrderDataSource {\n'
            '  final Map<String, dynamic> raw;\n'
            '  const OrderDataSource(this.raw);\n'
            '  Map<String, Object?> toJson() => raw;\n'
            '}\n',
      );

      final diagnostics = await BoundaryHygieneAuditor(root: root.path)
          .auditDirectory(Directory('${root.path}/lib'));

      final byCode = <String, int>{};
      for (final diagnostic in diagnostics) {
        byCode[diagnostic.code] = (byCode[diagnostic.code] ?? 0) + 1;
      }

      expect(byCode, containsPair('ZFA011', 1));
      expect(byCode, containsPair('ZFA012', 1));
      expect(byCode, containsPair('ZFA014', 1));
      for (final diagnostic in diagnostics) {
        expect(
          diagnostic.filePath,
          'lib/src/data/datasources/order_datasource.dart',
        );
      }
    });

    test('the emitted durable use case satisfies every additive rule', () {
      // The deferred parity case: generator output must pass the same
      // additive rules a hand-written file is held to.
      final violations = auditSource(
        "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        "import 'package:zuraffa_core/durable.dart';\n"
        '\n'
        'final class TransferFundsUseCase\n'
        '    extends ZfaDurableUseCase<TransferInput, TransferReceipt> {\n'
        '  const TransferFundsUseCase(super.runner);\n'
        '\n'
        '  @override\n'
        '  ZfaTask<TransferInput, TransferReceipt> buildTask('
        'TransferInput input) =>\n'
        '      ZfaTask<TransferInput, TransferReceipt>(\n'
        "        name: 'TransferFunds',\n"
        '        version: 1,\n'
        '        input: input,\n'
        '        extractIdentity: (input) => <String, Object?>{\n'
        "          'tenantId': input.tenantId,\n"
        "          'transferId': input.transferId,\n"
        '        },\n'
        '        encodeInitialInput: (value) => value.toWire(),\n'
        '        decodeFinalOutput: (wire) => TransferReceipt.fromWire(\n'
        '          wire,\n'
        '          mode: ZorphyWireMode.strict,\n'
        '        ).getOrThrow(),\n'
        '        phases: <ZfaTaskPhase<Object?, Object?>>[],\n'
        '      );\n'
        '}\n'
        '\n'
        'void registerTransferFundsDurableTask(\n'
        '  ZfaTaskRegistry registry,\n'
        '  TransferFundsUseCase useCase,\n'
        ') {\n'
        '  registry.register<TransferInput, TransferReceipt>(\n'
        "    taskName: 'TransferFunds',\n"
        '    decodeInitialInput: (wire) => TransferInput.fromWire(\n'
        '      wire,\n'
        '      mode: ZorphyWireMode.strict,\n'
        '    ).getOrThrow(),\n'
        '    buildTask: useCase.buildTask,\n'
        '  );\n'
        '}\n',
      );

      final additive = violations.where(
        (v) => const <String>{
          'ZFA000',
          'ZFA011',
          'ZFA012',
          'ZFA013',
          'ZFA014',
        }.contains(v.code),
      );

      expect(
        additive,
        isEmpty,
        reason: 'generated durable use case must satisfy the additive rules',
      );
    });
  });

  group('coexistence with the existing family', () {
    test('a file can violate an existing and an additive rule at once', () {
      write(
        'lib/src/domain/repositories/product_store.dart',
        'abstract class ProductStore {\n'
            '  Future<Result<Object?, AppFailure>> load(dynamic id, ZfaContext ctx);\n'
            '}\n',
      );

      final codes = audit().map((v) => v.code).toSet();

      expect(codes, contains('ZFA001'));
      expect(codes, contains('ZFA011'));
    });

    test('generated part files stay exempt from the tree audit', () {
      // `.zfa.dart` / `.zorphy.dart` are generator output: the generator is
      // held to the rules when it emits, not re-audited as hand-written code.
      write('lib/order.zfa.dart', 'void f(dynamic x) {}\n');
      write('lib/order.zorphy.dart', 'class Broken {\n x = ; }\n');

      expect(audit(), isEmpty);
    });
  });
}
