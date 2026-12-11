// Paired test for `lib/src/proof/proof_diagnostic.dart` — the typed model every
// proof producer reports through, and the aggregate `zfa proof check --json`
// prints.
//
// The wire form is a public contract (an editor, a CI annotator and the CLI all
// read it), so the tests pin the exact keys, the severity spelling, the
// one-line report format, the aggregate counts and the deterministic ordering —
// the things a consumer parses rather than eyeballs.

import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

ProofDiagnostic _error({
  String code = 'ZFA009',
  String filePath = 'lib/src/usecase/get_thing.dart',
  int line = 12,
  int column = 5,
  String message = 'extractIdentity reads the wall clock',
  String fixHint = '--> fix: derive the identity from canonical input fields',
}) => ProofDiagnostic.fromTrusted(
  code: code,
  severity: ProofSeverity.error,
  filePath: filePath,
  line: line,
  column: column,
  message: message,
  fixHint: fixHint,
);

ProofDiagnostic _warning({
  String code = 'ZFA013',
  String filePath = 'lib/src/usecase/list_things.dart',
  int line = 3,
  int column = 1,
}) => ProofDiagnostic.fromTrusted(
  code: code,
  severity: ProofSeverity.warning,
  filePath: filePath,
  line: line,
  column: column,
  message: 'a warning',
  fixHint: '--> fix: nothing to do',
);

void main() {
  group('ProofDiagnostic.toJson is the wire contract', () {
    test('it carries exactly the documented keys', () {
      expect(_error().toJson(), {
        'code': 'ZFA009',
        'severity': 'error',
        'filePath': 'lib/src/usecase/get_thing.dart',
        'line': 12,
        'column': 5,
        'message': 'extractIdentity reads the wall clock',
        'fixHint': '--> fix: derive the identity from canonical input fields',
      });
    });

    test('severity serializes as the enum NAME, not its index', () {
      expect(_error().toJson()['severity'], 'error');
      expect(_warning().toJson()['severity'], 'warning');
    });

    test('the wire form survives a JSON transport hop unchanged', () {
      final json = jsonEncode(_error().toJson());
      expect(jsonDecode(json), _error().toJson());
    });

    test(
      'an unlocated diagnostic reports 0/0 rather than omitting the keys',
      () {
        final unlocated = ProofDiagnostic.fromTrusted(
          code: 'ZFA001',
          severity: ProofSeverity.error,
          filePath: '<usecase_spec>',
          line: 0,
          column: 0,
          message: 'the spec declares no identity',
          fixHint: '--> fix: declare extractIdentity',
        );
        final json = unlocated.toJson();
        expect(json['line'], 0);
        expect(json['column'], 0);
        expect(json.containsKey('line'), isTrue);
        expect(json.containsKey('column'), isTrue);
      },
    );
  });

  group('ProofDiagnostic text forms', () {
    test('reportLine is `[CODE] SEVERITY file:line:col - message`', () {
      expect(
        _error().reportLine,
        '[ZFA009] ERROR lib/src/usecase/get_thing.dart:12:5 - '
        'extractIdentity reads the wall clock',
      );
      expect(
        _warning().reportLine,
        '[ZFA013] WARNING lib/src/usecase/list_things.dart:3:1 - a warning',
      );
    });

    test('toString renders every field of the value', () {
      final diagnostic = _error();
      expect(diagnostic.toString(), startsWith('ProofDiagnostic('));
      expect(diagnostic.toString(), contains('code: ZFA009'));
      expect(diagnostic.toString(), contains('severity: ProofSeverity.error'));
      expect(
        diagnostic.toString(),
        contains('message: extractIdentity reads the wall clock'),
      );
    });

    test('compares structurally', () {
      expect(_error(), equals(_error()));
      expect(_error().hashCode, equals(_error().hashCode));
      expect(_error(), isNot(equals(_warning())));
    });
  });

  group('ProofReport aggregates', () {
    test('counts split by severity and leave the diagnostics in order', () {
      final report = ProofReport(
        projectRoot: '/tmp/app',
        strict: false,
        passed: false,
        diagnostics: [
          _error(),
          _warning(),
          _error(code: 'ZFA010'),
        ],
      );
      expect(report.errorCount, 2);
      expect(report.warningCount, 1);
      expect(report.diagnostics.map((d) => d.code), [
        'ZFA009',
        'ZFA013',
        'ZFA010',
      ], reason: 'the report preserves the caller order it was given');
    });

    test('the diagnostics list is unmodifiable', () {
      final report = ProofReport(
        projectRoot: '/tmp/app',
        strict: false,
        passed: true,
        diagnostics: [_error()],
      );
      expect(() => report.diagnostics.add(_warning()), throwsUnsupportedError);
    });

    test(
      'exitCode defaults to the clean code and is carried when supplied',
      () {
        expect(
          ProofReport(
            projectRoot: '/tmp/app',
            strict: false,
            passed: true,
            diagnostics: const [],
          ).exitCode,
          ProofReport.exitClean,
        );
        final boundary = ProofReport(
          projectRoot: '/tmp/app',
          strict: false,
          passed: false,
          diagnostics: [_error()],
          exitCode: 2,
        );
        expect(boundary.exitCode, 2);
        expect(boundary.exitCode, isNot(ProofReport.exitClean));
      },
    );

    test('toJson carries the status, the summary and every diagnostic', () {
      final report = ProofReport(
        projectRoot: '/tmp/app',
        strict: true,
        passed: false,
        diagnostics: [_error(), _warning()],
      );
      final json = report.toJson();
      expect(json['projectRoot'], '/tmp/app');
      expect(json['strict'], isTrue);
      expect(json['passed'], isFalse);
      expect(json['exitCode'], ProofReport.exitClean);
      expect(json['status'], 'FAIL');
      expect(json['summary'], {'errors': 1, 'warnings': 1, 'total': 2});
      final diagnostics = json['diagnostics'] as List<Object?>;
      expect(diagnostics, hasLength(2));
      expect(
        diagnostics.first,
        _error().toJson(),
        reason: 'each entry is the diagnostic wire form, not a summary',
      );
    });

    test('byCode counts each code and orders the map by code', () {
      final report = ProofReport(
        projectRoot: '/tmp/app',
        strict: false,
        passed: false,
        diagnostics: [
          _error(code: 'ZFA013'),
          _error(code: 'ZFA009'),
          _warning(code: 'ZFA009'),
        ],
      );
      expect(report.byCode, {'ZFA009': 2, 'ZFA013': 1});
      expect(report.byCode.keys.toList(), [
        'ZFA009',
        'ZFA013',
      ], reason: 'the same tree must serialize the same bytes every run');
    });

    test('a clean run says PASS with an empty summary', () {
      final json = ProofReport(
        projectRoot: '/tmp/app',
        strict: true,
        passed: true,
        diagnostics: const [],
      ).toJson();
      expect(json['status'], 'PASS');
      expect(json['summary'], {'errors': 0, 'warnings': 0, 'total': 0});
      expect(json['diagnostics'], isEmpty);
    });
  });

  group('ProofReport.compareDiagnostics orders deterministically', () {
    test('it orders by filePath, then line, then column, then code', () {
      final b = _error(filePath: 'lib/b.dart', line: 1, column: 1);
      final a2 = _error(
        filePath: 'lib/a.dart',
        line: 9,
        column: 1,
        code: 'ZFA002',
      );
      final a1 = _error(
        filePath: 'lib/a.dart',
        line: 2,
        column: 7,
        code: 'ZFA001',
      );
      final a1LaterCol = _error(
        filePath: 'lib/a.dart',
        line: 2,
        column: 9,
        code: 'ZFA001',
      );
      final a1LaterCode = _error(
        filePath: 'lib/a.dart',
        line: 2,
        column: 7,
        code: 'ZFA003',
      );

      final sorted = [b, a2, a1LaterCol, a1LaterCode, a1]
        ..sort(ProofReport.compareDiagnostics);

      expect(
        sorted.map((d) => '${d.filePath}:${d.line}:${d.column}:${d.code}'),
        [
          'lib/a.dart:2:7:ZFA001',
          'lib/a.dart:2:7:ZFA003',
          'lib/a.dart:2:9:ZFA001',
          'lib/a.dart:9:1:ZFA002',
          'lib/b.dart:1:1:ZFA009',
        ],
      );
    });

    test('the same set always produces the same order', () {
      final diagnostics = [
        _error(filePath: 'lib/z.dart'),
        _warning(filePath: 'lib/a.dart', line: 4),
        _error(filePath: 'lib/a.dart', line: 2),
        _warning(filePath: 'lib/m.dart'),
      ];
      final first = [...diagnostics]..sort(ProofReport.compareDiagnostics);
      final second = [
        diagnostics[2],
        diagnostics[0],
        diagnostics[3],
        diagnostics[1],
      ]..sort(ProofReport.compareDiagnostics);
      expect(
        first.map((d) => d.reportLine),
        second.map((d) => d.reportLine),
        reason: 'a tree must audit to a byte-identical report every run',
      );
    });

    test('a diagnostic compares equal to itself', () {
      final diagnostic = _error();
      expect(ProofReport.compareDiagnostics(diagnostic, diagnostic), 0);
    });
  });
}
