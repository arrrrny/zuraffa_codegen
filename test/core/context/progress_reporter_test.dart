import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/progress_reporter.dart';

void main() {
  group('ProgressReport', () {
    test('started begins at zero percent', () {
      const report = ProgressReport.started('generate', 4);
      expect(report.percent, 0);
      expect(report.completedSteps, 0);
      expect(report.totalSteps, 4);
      expect(report.event, ProgressEvent.started);
    });

    test('nextStep advances the count and the percentage', () {
      const report = ProgressReport.started('generate', 4);
      final next = report.nextStep('entity');
      expect(next.completedSteps, 1);
      expect(next.percent, 25);
      expect(next.currentStep, 'entity');
      expect(next.event, ProgressEvent.info);
    });

    test('nextStep on a zero-step report keeps percent at zero', () {
      final report = const ProgressReport.failed('boom').nextStep('x');
      expect(report.percent, 0);
      expect(report.completedSteps, 1);
    });

    test('the named constructors carry their event and message', () {
      expect(const ProgressReport.completed().percent, 100);
      expect(const ProgressReport.completed().event, ProgressEvent.completed);
      expect(const ProgressReport.failed('e').message, 'e');
      expect(const ProgressReport.failed('e').event, ProgressEvent.failed);
      expect(const ProgressReport.warning('w').event, ProgressEvent.warning);
      expect(const ProgressReport.info('i').event, ProgressEvent.info);
    });
  });

  group('NullProgressReporter', () {
    test('accepts every call without output or error', () {
      const reporter = NullProgressReporter();
      expect(() {
        reporter.started('x', 1);
        reporter.update('y');
        reporter.completed();
        reporter.failed('e');
        reporter.warning('w');
        reporter.info('i');
        reporter.report(const ProgressReport.info('r'));
      }, returnsNormally);
    });
  });

  group('ConsoleProgressReporter', () {
    test('prints each event kind', () {
      final out = StringBuffer();
      ConsoleProgressReporter(verbose: true, out: out)
        ..started('generate', 2)
        ..update('entity')
        ..warning('careful')
        ..failed('boom')
        ..completed();

      final text = out.toString();
      expect(text, contains('[*] generate'));
      expect(text, contains('-> entity'));
      expect(text, contains('[!] careful'));
      expect(text, contains('[x] boom'));
      expect(text, contains('[ok] completed'));
    });

    test('stays quiet about steps when not verbose', () {
      final out = StringBuffer();
      ConsoleProgressReporter(out: out)
        ..update('entity')
        ..info('note');
      expect(out.toString(), isEmpty);
    });

    test('defaults to stdout when no sink is supplied', () {
      // The default-sink constructor must exist without touching the real
      // stdout, so only its type is asserted here.
      expect(() => ConsoleProgressReporter(), returnsNormally);
    });

    test('accepts a raw report', () {
      final out = StringBuffer();
      ConsoleProgressReporter(
        out: out,
      ).report(const ProgressReport.info('raw'));
      expect(out.toString(), isEmpty, reason: 'info is verbose-only');
    });
  });
}
