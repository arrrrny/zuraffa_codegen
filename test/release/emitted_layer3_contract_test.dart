import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

import '../support/zuraffa_core_gate.dart';

/// The emitted Layer 3 packages hold themselves to the same rules they enforce
/// on consumer apps (issue #233), over the REAL emission this time.
///
/// The previous version of this file built a one-capability toy manifest
/// (`clock`, the stale `8.0.0-dev.6` pin) and ran it through
/// [ZuraffaPackageEmitter] only (issue #2199). That shape could never see the
/// real kernel surface, the other seven capabilities, the Flutter bridges, or
/// the `ZuraffaFlutterPackageEmitter` — so a raw throw or a parse error that
/// only appears in the full emission shipped green.
///
/// This version reads the FULL resolved manifest through `ManifestReader` (all
/// capabilities and bridges, the live kernel version) and scans BOTH emitters,
/// asserting zero parse errors and that every raw `StateError` /
/// `UnsupportedError` throw is an explicitly documented test-harness or
/// debug-only throw, keyed by emitted path + symbol. The one existing contract
/// that has nothing to do with emission shape — `ZuraffaBootstrap.run` takes
/// no `bool` — is kept as the negative control for unaffected behaviour.
void main() {
  late Manifest manifest;
  late Map<String, String> zuraffaDart;
  late Map<String, String> flutterDart;

  setUpAll(() {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      fail(
        'zuraffa_core is not resolvable from .dart_tool/package_config.json — '
        'the contract needs the real kernel, not a toy manifest',
      );
    }
    manifest = ManifestReader(
      coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
    ).read();
    zuraffaDart = _dartFiles(const ZuraffaPackageEmitter().emit(manifest));
    flutterDart = _dartFiles(
      const ZuraffaFlutterPackageEmitter().emit(manifest),
    );
  });

  group('the manifest is the full resolved one, not the old toy', () {
    test(
      'reads every capability, bridge and surface symbol from the kernel',
      () {
        expect(
          manifest.capabilities.map((c) => c.name),
          containsAll([
            'clock',
            'crypto_hash',
            'i18n',
            'idempotency_owner',
            'key_value_store',
            'random_id',
            'scheduler',
            'session',
          ]),
          reason:
              'all eight capabilities the kernel offers must be read, not a '
              'one-capability toy',
        );
        expect(manifest.bridges, hasLength(21));
        expect(manifest.publicSurface, hasLength(greaterThan(300)));
        // The old toy pinned the stale 8.0.0-dev.6; the manifest must carry the
        // live kernel version the barrel was read from.
        expect(manifest.coreVersion, isNot('8.0.0-dev.6'));
        expect(manifest.coreVersion, isNotEmpty);
      },
    );
  });

  group('full two-emitter emission parses cleanly', () {
    test('neither emitter produces a file with parse errors', () {
      final offenders = <String>[];
      for (final entry in _allDartFiles(zuraffaDart, flutterDart).entries) {
        final result = parseString(
          content: entry.value,
          path: entry.key,
          throwIfDiagnostics: false,
        );
        if (result.errors.isNotEmpty) {
          offenders.add(
            '${entry.key}: '
            '${result.errors.map((e) => e.message).join(' | ')}',
          );
        }
      }
      expect(
        offenders,
        isEmpty,
        reason:
            'a full two-emitter emission that does not parse is a defect — '
            'the old toy manifest could not surface one:\n${offenders.join('\n')}',
      );
    });
  });

  group('full two-emitter emission: raw throws are documented only', () {
    test('every StateError / UnsupportedError throw is a documented one', () {
      final offenders = <String>[];
      final seen = <String>{};
      for (final entry in _allDartFiles(zuraffaDart, flutterDart).entries) {
        final scan = _RawThrowScan()
          ..collect(
            parseString(
              content: entry.value,
              path: entry.key,
              throwIfDiagnostics: false,
            ).unit,
          );
        for (final symbol in scan.found) {
          final key = '${entry.key} :: throw $symbol';
          seen.add(key);
          if (!_documentedThrows.containsKey(key)) offenders.add(key);
        }
      }
      expect(
        offenders,
        isEmpty,
        reason:
            'an undocumented raw throw in the full emission is a defect — the '
            'old toy manifest missed these:\n${offenders.join('\n')}',
      );
      // No stale allowlist entries: every documented throw must actually be
      // emitted, or the allowlist is drifting and hides nothing.
      final stale =
          _documentedThrows.keys.where((k) => !seen.contains(k)).toList()
            ..sort();
      expect(
        stale,
        isEmpty,
        reason:
            'the documented-throw allowlist names emitted throws that are not '
            'in the full emission (stale entry — the allowlist must not grow '
            'without the throw it justifies):\n${stale.join('\n')}',
      );
    });
  });

  group('unaffected behaviour (negative control)', () {
    test('the emitted ZuraffaBootstrap.run takes no bool parameter', () {
      // #2020 moved the facade into its own parts, so search every zuraffa
      // artifact and keep pinning the shape of `run` (policy values, not bool)
      // on the full emission too.
      final bootstrapUnit =
          <CompilationUnit>[
            for (final entry in zuraffaDart.entries)
              parseString(
                content: entry.value,
                path: entry.key,
                throwIfDiagnostics: false,
              ).unit,
          ].firstWhere(
            (unit) => unit.declarations.any(
              (d) =>
                  d is ClassDeclaration &&
                  d.namePart.typeName.lexeme == 'ZuraffaBootstrap',
            ),
            orElse: () =>
                fail('no emitted zuraffa artifact declares ZuraffaBootstrap'),
          );
      final bootstrap = bootstrapUnit.declarations
          .whereType<ClassDeclaration>()
          .firstWhere((c) => c.namePart.typeName.lexeme == 'ZuraffaBootstrap');
      final run = bootstrap.body.members
          .whereType<MethodDeclaration>()
          .firstWhere((m) => m.name.lexeme == 'run');

      final bools = <String>[];
      for (final parameter
          in run.parameters?.parameters ?? const <FormalParameter>[]) {
        final type = parameter.type;
        if (type == null) continue;
        final text = type.toSource();
        if (text == 'bool' || text == 'bool?') {
          bools.add('${parameter.name?.lexeme ?? '?'}: $text');
        }
      }
      expect(
        bools,
        isEmpty,
        reason:
            'ZuraffaBootstrap.run must select behaviour with policy values, '
            'not booleans: ${bools.join(', ')}',
      );
    });
  });
}

/// The documented raw throws in the full two-emitter emission, keyed by
/// `<emitted path> :: throw <Symbol>`.
///
/// Every entry is either an emitted test harness (its own throwaway probe that
/// expects a failure) or a debug/test-only accessor the emitter itself
/// documents as debug/test-only — never library code that a caller would hit
/// in release. A full emission with any throw NOT listed here is a defect.
///
/// Populated from the measured full emission (8 capabilities, 21 bridges, 352
/// surface symbols, core 8.0.0-dev.75): three `StateError` sites, all
/// documented — see the red run captured before this allowlist was filled.
const Map<String, String> _documentedThrows = <String, String>{
  // Emitted test harness: the facade's own smoke probe throws StateError on a
  // failed precondition — a throwaway probe, not library code a caller hits.
  'test/smoke_test.dart :: throw StateError':
      'the emitted smoke test\'s own precondition probe (test harness)',
  // Debug/test-only accessor: `ZfaSignalBuilder.leakDetector()` throws
  // StateError only when asserts are disabled and the detector was never
  // allocated; the emitter documents it as debug/test-only in the emitted doc
  // comment (see flutter_bridge_widgets.dart, `leakDetector`). Not release
  // library behavior.
  'lib/src/bridges/zfa_signal_builder.dart :: throw StateError':
      'ZfaSignalBuilder.leakDetector() — documented debug/test-only throw',
  // Emitted test harness: the reaction-listener bridge test\'s own probe.
  'test/bridges/zfa_reaction_listener_test.dart :: throw StateError':
      'the emitted bridge test\'s own precondition probe (test harness)',
};

/// The emitted `.dart` files of one emitter, keyed by path (non-Dart ops such
/// as `pubspec.yaml` / `CHANGELOG.md` are not source and are excluded).
Map<String, String> _dartFiles(List<FileOperation> ops) => {
  for (final op in ops)
    if (op.path.endsWith('.dart') && op.content != null) op.path: op.content!,
};

/// Both emitters' Dart files, keyed by path. The two emitters emit disjoint
/// paths (`test/smoke_test.dart` + `lib/src/**` for `zuraffa`, the bridges /
/// navigation / `test/bridges/**` for `zuraffa_flutter`), so no path collides.
Map<String, String> _allDartFiles(
  Map<String, String> zuraffa,
  Map<String, String> flutter,
) => {...zuraffa, ...flutter};

/// Collects every `throw StateError(...)` / `throw UnsupportedError(...)`
/// (constructor call or tear-off) from one parsed compilation unit.
final class _RawThrowScan extends RecursiveAstVisitor<void> {
  final List<String> found = <String>[];

  void collect(CompilationUnit unit) => unit.accept(this);

  @override
  void visitThrowExpression(ThrowExpression node) {
    final name = _rawErrorName(node.expression);
    if (name != null) found.add(name);
    super.visitThrowExpression(node);
  }

  String? _rawErrorName(Expression expression) {
    const raw = <String>{'StateError', 'UnsupportedError'};
    switch (expression) {
      case MethodInvocation(:final methodName, :final target):
        if (raw.contains(methodName.name)) return methodName.name;
        if (target is SimpleIdentifier && raw.contains(target.name)) {
          return target.name;
        }
      case InstanceCreationExpression(:final constructorName):
        final name = constructorName.type.name.lexeme;
        if (raw.contains(name)) return name;
      case SimpleIdentifier(:final name):
        if (raw.contains(name)) return name;
    }
    return null;
  }
}
