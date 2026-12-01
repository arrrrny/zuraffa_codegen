/// Parses Dart source text into an `analyzer` compilation unit.
///
/// The single entry point every AST utility in this package uses to turn text
/// into a typed [CompilationUnit]; callers never call `parseString` directly, so
/// the feature set and parse options stay consistent across the kernel.
library;

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart' as analysis;
import 'package:analyzer/dart/ast/ast.dart';

/// Parses Dart [source] into a [CompilationUnit].
///
/// Parsing is lossless with respect to the original text: every node carries the
/// offsets it was parsed from, so [AstHelper.sourceOf] can recover exact slices
/// of [source] for non-destructive editing.
abstract final class FileParser {
  /// Parses [source] with the latest language features enabled.
  static CompilationUnit parseString(String source) {
    final result = analysis.parseString(
      content: source,
      featureSet: FeatureSet.latestLanguageVersion(),
      throwIfDiagnostics: false,
    );
    return result.unit;
  }
}
