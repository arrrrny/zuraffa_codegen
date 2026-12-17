part of 'v7_to_v8_codemod.dart';

/// The v7 -> v8 codemod.
final class V7ToV8Codemod {
  /// Creates a codemod.
  ///
  /// [zuraffaMajorVersion] is the major version of the `zuraffa` package the
  /// migrated app resolves (read from `.dart_tool/package_config.json` by the
  /// CLI). When it is `7`, every `package:zuraffa` import is also reported as
  /// `ZFA017`; `null` means the caller cannot resolve it and only the removed
  /// sub-library imports are handled.
  const V7ToV8Codemod({this.zuraffaMajorVersion});

  /// The resolved `zuraffa` major version, or `null` when unknown.
  final int? zuraffaMajorVersion;

  /// Removed v7 `zuraffa` sub-library imports and their v8 home.
  ///
  /// v8 collapsed the v7 shards onto two public libraries: the runtime barrel
  /// `zuraffa.dart` and the test-only `zuraffa_testing.dart`.
  static const Map<String, String> importRewrites = <String, String>{
    'package:zuraffa/agent.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/zuraffa/agent.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/feature_flags.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/skin.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/zap.dart': 'package:zuraffa/zuraffa.dart',
    'package:zuraffa/mock.dart': 'package:zuraffa/zuraffa_testing.dart',
    'package:zuraffa/simulation.dart': 'package:zuraffa/zuraffa_testing.dart',
  };

  /// Migrates one [source] at [path].
  ///
  /// A source that does not parse is returned unchanged with one `ZFA000`
  /// diagnostic per parser error: a file that does not parse cannot be
  /// proven, so it is never half-rewritten.
  V7ToV8FileResult migrate({required String path, required String source}) {
    final parsed = parseString(content: source, throwIfDiagnostics: false);
    final lineInfo = parsed.lineInfo;
    if (parsed.errors.isNotEmpty) {
      return V7ToV8FileResult(
        path: path,
        input: source,
        output: source,
        edits: const <V7ToV8Edit>[],
        diagnostics: _sorted(<V7ToV8Diagnostic>[
          for (final error in parsed.errors)
            V7ToV8Diagnostic(
              rule: BoundaryRule.syntaxError,
              line: lineInfo.getLocation(error.offset).lineNumber,
              column: lineInfo.getLocation(error.offset).columnNumber,
              message: error.message,
            ),
        ]),
      );
    }
    final receivers = <String>{};
    parsed.unit.accept(_TokenReceiverCollector(receivers));
    final visitor = _V7ToV8Visitor(
      path: path,
      source: source,
      lineInfo: lineInfo,
      tokenReceivers: receivers,
      zuraffaMajorVersion: zuraffaMajorVersion,
    );
    parsed.unit.accept(visitor);
    final edits = visitor.finalEdits();
    final diagnostics = _sorted(visitor.diagnostics);
    return V7ToV8FileResult(
      path: path,
      input: source,
      output: _apply(source, edits),
      edits: edits,
      diagnostics: diagnostics,
    );
  }

  /// [diagnostics] sorted by position, then deduplicated.
  static List<V7ToV8Diagnostic> _sorted(List<V7ToV8Diagnostic> diagnostics) {
    final sorted = List<V7ToV8Diagnostic>.of(diagnostics)
      ..sort((a, b) {
        final byLine = a.line.compareTo(b.line);
        if (byLine != 0) return byLine;
        final byColumn = a.column.compareTo(b.column);
        if (byColumn != 0) return byColumn;
        return a.code.compareTo(b.code);
      });
    final seen = <String>{};
    return <V7ToV8Diagnostic>[
      for (final diagnostic in sorted)
        if (seen.add(
          '${diagnostic.code}:${diagnostic.line}:${diagnostic.column}:'
          '${diagnostic.message}',
        ))
          diagnostic,
    ];
  }

  /// Applies [edits] to [source].
  ///
  /// Edits are applied from the end so earlier offsets stay valid, and an edit
  /// overlapping one already applied (a nested span) is skipped: the outer
  /// edit owns the region.
  static String _apply(String source, List<V7ToV8Edit> edits) {
    if (edits.isEmpty) return source;
    final unique = <V7ToV8Edit>[];
    final seen = <String>{};
    for (final edit in edits) {
      if (seen.add('${edit.offset}:${edit.length}')) unique.add(edit);
    }
    // Keep the outermost span: an edit strictly inside a longer one is dropped
    // here, so the outer edit owns the region (a second migration pass, which
    // the command's drift exit invites, completes the inner rewrite).
    final outer = <V7ToV8Edit>[
      for (final edit in unique)
        if (edit.length == 0 ||
            !unique.any(
              (other) =>
                  other.length > edit.length &&
                  other.offset <= edit.offset &&
                  other.end >= edit.end,
            ))
          edit,
    ];
    final ordered = outer
      ..sort((a, b) {
        final byOffset = b.offset.compareTo(a.offset);
        return byOffset != 0 ? byOffset : b.length.compareTo(a.length);
      });
    var buffer = source;
    var appliedStart = source.length + 1;
    for (final edit in ordered) {
      if (edit.end > appliedStart) continue;
      buffer =
          '${buffer.substring(0, edit.offset)}${edit.replacement}'
          '${buffer.substring(edit.end)}';
      appliedStart = edit.offset;
    }
    return buffer;
  }
}
