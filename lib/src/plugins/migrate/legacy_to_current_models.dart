/// The value types the v7 -> v8 codemod reports with (split out of
/// `legacy_to_current_codemod.dart` so the codemod stays under the module-size
/// ceiling).
library;

import '../../proof/boundary_hygiene_auditor.dart';

/// One source span the codemod replaces with [replacement].
final class LegacyToCurrentEdit {
  /// Creates an edit.
  const LegacyToCurrentEdit({
    required this.offset,
    required this.length,
    required this.replacement,
    required this.line,
    required this.reason,
  });

  /// The 0-based offset of the span in the source.
  final int offset;

  /// The length of the span.
  final int length;

  /// The text written in place of the span.
  final String replacement;

  /// The 1-based line of the span, for the report.
  final int line;

  /// What the edit did, in one line.
  final String reason;

  /// The exclusive end offset.
  int get end => offset + length;
}

/// One v7 site the codemod could not rewrite mechanically.
final class LegacyToCurrentDiagnostic {
  /// Creates a diagnostic.
  const LegacyToCurrentDiagnostic({
    required this.rule,
    required this.line,
    required this.column,
    required this.message,
  });

  /// The proof rule whose code and fix hint the diagnostic carries.
  final BoundaryRule rule;

  /// The 1-based source line.
  final int line;

  /// The 1-based source column.
  final int column;

  /// What is left to migrate, in one line.
  final String message;

  /// The stable `ZFA0NN` wire code.
  String get code => rule.code;

  /// The full report line, ending with the `--> fix:` prescription.
  String get reportLine =>
      '$code $line:$column: $message\n--> fix: ${rule.fixHint}';
}

/// The codemod's result for one file.
final class LegacyToCurrentFileResult {
  /// Creates a result.
  const LegacyToCurrentFileResult({
    required this.path,
    required this.input,
    required this.output,
    required this.edits,
    required this.diagnostics,
  });

  /// The repo-relative file path.
  final String path;

  /// The source as read.
  final String input;

  /// The migrated source ([input] when nothing matched).
  final String output;

  /// The span edits applied, in source order.
  final List<LegacyToCurrentEdit> edits;

  /// The sites left for a human, sorted by line then column.
  final List<LegacyToCurrentDiagnostic> diagnostics;

  /// Whether the codemod changed the file.
  bool get changed => output != input;

  /// One report line per edit, then one per diagnostic.
  List<String> get reportLines => <String>[
    for (final edit in edits) 'rewrite $path:${edit.line}: ${edit.reason}',
    for (final diagnostic in diagnostics)
      '${diagnostic.code} $path:${diagnostic.line}:${diagnostic.column}: '
          '${diagnostic.message}\n--> fix: ${diagnostic.rule.fixHint}',
  ];
}
