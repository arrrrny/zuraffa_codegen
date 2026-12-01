/// Progress reporting for long-running generation.
///
/// A generator reports through this seam rather than printing, so the CLI
/// can render a bar, a test can assert the sequence, and a library consumer
/// can drop every update.
library;

import 'dart:io';

/// The kind of a progress event.
enum ProgressEvent { started, completed, failed, warning, info }

/// One progress update: a message, a percentage and an optional step label.
class ProgressReport {
  const ProgressReport({
    required this.message,
    required this.percent,
    required this.currentStep,
    required this.totalSteps,
    required this.completedSteps,
    required this.event,
  });

  /// The first event of a long-running operation.
  const ProgressReport.started(String message, int totalSteps)
    : this(
        message: message,
        percent: 0,
        currentStep: null,
        totalSteps: totalSteps,
        completedSteps: 0,
        event: ProgressEvent.started,
      );

  /// The terminal success event.
  const ProgressReport.completed()
    : this(
        message: '',
        percent: 100,
        currentStep: null,
        totalSteps: 0,
        completedSteps: 0,
        event: ProgressEvent.completed,
      );

  /// A failure event.
  const ProgressReport.failed(String error)
    : this(
        message: error,
        percent: 0,
        currentStep: null,
        totalSteps: 0,
        completedSteps: 0,
        event: ProgressEvent.failed,
      );

  /// A warning event.
  const ProgressReport.warning(String message)
    : this(
        message: message,
        percent: 0,
        currentStep: null,
        totalSteps: 0,
        completedSteps: 0,
        event: ProgressEvent.warning,
      );

  /// An informational event.
  const ProgressReport.info(String message)
    : this(
        message: message,
        percent: 0,
        currentStep: null,
        totalSteps: 0,
        completedSteps: 0,
        event: ProgressEvent.info,
      );

  final String message;

  /// How far along the operation is, 0-100.
  final int percent;

  /// The step being reported, when the event names one.
  final String? currentStep;

  /// How many steps the operation declared.
  final int totalSteps;

  /// How many steps have completed.
  final int completedSteps;

  final ProgressEvent event;

  /// A copy advanced by one step, with [step] as its label.
  ProgressReport nextStep(String step) {
    final nextCompleted = completedSteps + 1;
    return ProgressReport(
      message: message,
      percent: totalSteps > 0 ? (nextCompleted / totalSteps * 100).round() : 0,
      currentStep: step,
      totalSteps: totalSteps,
      completedSteps: nextCompleted,
      event: ProgressEvent.info,
    );
  }
}

/// Receives [ProgressReport] updates.
abstract class ProgressReporter {
  /// Delivers one report.
  void report(ProgressReport report);

  /// Opens a new operation with [totalSteps] steps.
  void started(String message, int totalSteps);

  /// Advances to [currentStep].
  void update(String currentStep);

  /// Closes the operation successfully.
  void completed();

  /// Closes the operation with [error].
  void failed(String error);

  /// Reports a warning.
  void warning(String message);

  /// Reports an informational note.
  void info(String message);
}

/// A [ProgressReporter] that discards every report — the no-op default.
class NullProgressReporter implements ProgressReporter {
  const NullProgressReporter();

  @override
  void report(ProgressReport report) {}

  @override
  void started(String message, int totalSteps) {}

  @override
  void update(String currentStep) {}

  @override
  void completed() {}

  @override
  void failed(String error) {}

  @override
  void warning(String message) {}

  @override
  void info(String message) {}
}

/// A [ProgressReporter] that writes human-readable lines to [out].
class ConsoleProgressReporter implements ProgressReporter {
  ConsoleProgressReporter({this.verbose = false, StringSink? out}) : _out = out;

  /// Whether per-step detail is printed.
  final bool verbose;

  final StringSink? _out;

  void _line(String text) => (_out ?? stdout).writeln(text);

  @override
  void report(ProgressReport report) {
    switch (report.event) {
      case ProgressEvent.started:
        _line('[*] ${report.message}');
      case ProgressEvent.info:
        if (verbose) _line('    -> ${report.currentStep ?? report.message}');
      case ProgressEvent.completed:
        _line('[ok] completed');
      case ProgressEvent.failed:
        _line('[x] ${report.message}');
      case ProgressEvent.warning:
        _line('[!] ${report.message}');
    }
  }

  @override
  void started(String message, int totalSteps) =>
      report(ProgressReport.started(message, totalSteps));

  @override
  void update(String currentStep) {
    if (verbose) report(ProgressReport.info(currentStep));
  }

  @override
  void completed() => report(const ProgressReport.completed());

  @override
  void failed(String error) => report(ProgressReport.failed(error));

  @override
  void warning(String message) => report(ProgressReport.warning(message));

  @override
  void info(String message) {
    if (verbose) report(ProgressReport.info(message));
  }
}
