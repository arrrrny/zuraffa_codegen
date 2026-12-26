// zci-manifest-check: ignore-file — proof-auditor test — names the banned symbols it asserts are detected
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/proof/app_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';

/// `AGENTS.md` documents the proof rules so an agent can read what
/// `zfa proof check` enforces without opening the auditor. A doc table that
/// drifts from `BoundaryRule` is worse than no table — it teaches the wrong
/// code — so this pins every rule to exactly one documented row, and the
/// receipt phases and exit codes to the constants the CLI really returns.
void main() {
  late String agents;
  setUp(() {
    agents = File('AGENTS.md').readAsStringSync();
  });

  /// The full source of the library at [path]: the parent file plus every
  /// `part` it declares, so a raise site moved into a part is still seen.
  String librarySource(String path) {
    final source = File(path).readAsStringSync();
    final dir = p.dirname(path);
    final parts = RegExp(r"^part '([^']+)';", multiLine: true)
        .allMatches(source)
        .map((match) => File(p.join(dir, match.group(1)!)).readAsStringSync());
    return [source, ...parts].join('\n');
  }

  /// The cells of the single table row that starts with `| `code` |`.
  List<String> cellsOf(String code) {
    final rows = agents
        .split('\n')
        .where((l) => l.startsWith('| `$code` |'))
        .toList();
    expect(
      rows,
      hasLength(1),
      reason: 'AGENTS.md must document $code in exactly one table row',
    );
    return rows.single.split('|');
  }

  group('AGENTS.md proof rules table', () {
    test('every BoundaryRule is documented, and no invented code is', () {
      final documented = RegExp(
        r'^\| `(ZFA\d{3})` \|',
        multiLine: true,
      ).allMatches(agents).map((m) => m.group(1)).toSet();
      expect(
        documented,
        BoundaryRule.values.map((r) => r.code).toSet(),
        reason: 'the documented rule set must equal BoundaryRule.values',
      );
    });

    test('every rule row states a condition and a fix', () {
      for (final rule in BoundaryRule.values) {
        final cells = cellsOf(rule.code);
        // ['', ' `code` ', ' Raised when ', ' Grade ', ' fix ', '']
        expect(cells, hasLength(6), reason: rule.code);
        expect(cells[2].trim(), isNotEmpty, reason: '${rule.code} condition');
        expect(cells[4].trim(), isNotEmpty, reason: '${rule.code} fix');
      }
    });

    test('the documented codes are listed in ascending order', () {
      final codes = RegExp(
        r'^\| `(ZFA\d{3})` \|',
        multiLine: true,
      ).allMatches(agents).map((m) => m.group(1)!).toList();
      expect(codes, [...codes]..sort(), reason: 'rows must be sorted by code');
    });

    test('ZFA009 is documented as the one rule --strict promotes', () {
      expect(
        cellsOf(BoundaryRule.durableTaskIdentity.code)[3],
        contains('warning'),
      );
      for (final rule in BoundaryRule.values) {
        if (rule == BoundaryRule.durableTaskIdentity) continue;
        expect(
          cellsOf(rule.code)[3],
          isNot(contains('warning')),
          reason:
              '${rule.code} is always an error — do not document it as a warning',
        );
      }
    });

    test('ZFA008 is documented as declared but not yet raised', () {
      // Whether the auditor raises a rule is a property of the source, not of
      // the doc: read it, so a raise site landing for contractSkew fails this
      // test until the doc row (and this assertion) are updated together.
      final auditor = librarySource(
        'lib/src/proof/boundary_hygiene_auditor.dart',
      );
      final raiseSites = RegExp(r'rule:\s*BoundaryRule\.contractSkew')
          .allMatches(auditor)
          .length;
      final cells = cellsOf(BoundaryRule.contractSkew.code);
      if (raiseSites == 0) {
        expect(
          cells[2].toLowerCase(),
          contains('not yet raised'),
          reason: 'ZFA008 has no raise site, so the doc must say so',
        );
        expect(cells[3].trim(), '—');
      } else {
        expect(
          cells[2].toLowerCase(),
          isNot(contains('not yet raised')),
          reason: 'ZFA008 is raised now — document its condition and grade',
        );
        expect(cells[3].trim(), '`error`');
      }
    });

    test('the four consumer-app rules are documented as errors (#230)', () {
      // The exact row text each code must carry: the app scope (`--app`) and
      // the shape it forbids, so a row that drifts from its detector fails
      // here instead of teaching the wrong rule.
      const appRules = <String, String>{
        'ZFA015': 'hand-written class',
        'ZFA016': 'package:get_it',
        'ZFA017': 'CancelToken',
        'ZFA018': 'phase body',
      };
      for (final entry in appRules.entries) {
        final cells = cellsOf(entry.key);
        expect(cells[2], contains(entry.value), reason: entry.key);
        expect(
          cells[2],
          contains('--app'),
          reason: '${entry.key} is a consumer-app rule — say so',
        );
        expect(cells[3].trim(), '`error`', reason: entry.key);
        expect(cells[4].trim(), isNotEmpty, reason: '${entry.key} fix');
      }
    });

    test('the app auditor detects exactly the four documented app rules', () {
      final auditor = librarySource('lib/src/proof/app_hygiene_auditor.dart');
      final appRules = BoundaryRule.values.where(
        (rule) =>
            rule.code.compareTo('ZFA015') >= 0 &&
            rule.code.compareTo('ZFA018') <= 0,
      );
      expect(appRules.map((rule) => rule.code).toList(), [
        'ZFA015',
        'ZFA016',
        'ZFA017',
        'ZFA018',
      ]);
      for (final rule in appRules) {
        expect(
          auditor,
          contains('BoundaryRule.${rule.name}'),
          reason: '${rule.code} is documented but never raised',
        );
      }
    });

    test('the allowlist discipline and its synthetic code are documented', () {
      expect(agents, contains(AppHygieneAuditor.allowlistPath));
      expect(agents, contains(AppHygieneAuditor.allowlistCode));
      expect(agents, contains(AppHygieneAuditor.generatedHeader));
    });

    test('the receipt phase codes and exit codes match the chain runner', () {
      final receiptCodes = RegExp(
        r'^\| `(ZFA_RECEIPT_[A-Z]+)` \|',
        multiLine: true,
      ).allMatches(agents).map((m) => m.group(1)!).toSet();
      expect(receiptCodes, <String>{
        ProofChainRunner.receiptDriftCode,
        ProofChainRunner.receiptSkewCode,
        ProofChainRunner.receiptMissingCode,
      });
      expect(
        cellsOf(ProofChainRunner.receiptDriftCode)[3].trim(),
        '`${ProofChainRunner.exitDrift}`',
      );
      expect(
        cellsOf(ProofChainRunner.receiptSkewCode)[3].trim(),
        '`${ProofChainRunner.exitVersionSkew}`',
      );
      expect(
        cellsOf(ProofChainRunner.receiptMissingCode)[3].trim(),
        '`${ProofChainRunner.exitMissingReceipt}`',
      );
    });

    test('the two exit-code scales are documented and kept apart', () {
      // ProofReport.exitCode is the failing PHASE's code; the process exit is
      // ExitProtocol's. The doc must state both and say they differ.
      final start = agents.indexOf('`ProofReport.exitCode`');
      final end = agents.indexOf('**`--strict` promotes exactly one rule');
      expect(
        start,
        greaterThan(0),
        reason: 'the exit-code paragraph is missing',
      );
      expect(end, greaterThan(start));
      final paragraph = agents.substring(start, end);
      expect(
        paragraph,
        contains(
          '`0` clean, `1` drift, `2` boundary violation, `3` missing receipt, '
          '`${ProofChainRunner.exitVersionSkew}` version skew',
        ),
      );
      expect(
        paragraph,
        contains(
          '`0` pass, `1` fail, `2` usage, `3` skew drift, '
          '`${ExitProtocol.conflict}` conflict',
        ),
      );
      expect(paragraph, contains('**not** the process exit code'));
    });
  });
}
