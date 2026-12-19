/// Parses Dart source text into an `analyzer` compilation unit.
///
/// The single entry point every AST utility in this package uses to turn text
/// into a typed [CompilationUnit]; callers never call `parseString` directly, so
/// the feature set and parse options stay consistent across the kernel.
library;

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart' as analysis;
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';

/// Thrown by [FileParser.parseStrict] when the source has syntax errors.
class FileParserException implements Exception {
  FileParserException(this.errors);

  /// Every diagnostic the parser reported, in source order.
  final List<Diagnostic> errors;

  /// A one-line summary of [errors] for logs and test failures.
  String get message =>
      'source has ${errors.length} syntax error(s): '
      '${errors.map((error) => error.message).join('; ')}';

  @override
  String toString() => 'FileParserException: $message';
}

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

  /// Parses [source] and fails closed on syntax errors.
  ///
  /// [parseString] returns the analyzer's recovery AST, whose offsets are
  /// guesses when the text is broken; an edit built on them corrupts the
  /// source. This variant throws [FileParserException] instead, carrying every
  /// diagnostic so a caller can refuse a file it cannot trust.
  static CompilationUnit parseStrict(String source) {
    final result = analysis.parseString(
      content: source,
      featureSet: FeatureSet.latestLanguageVersion(),
      throwIfDiagnostics: false,
    );
    if (result.errors.isNotEmpty) throw FileParserException(result.errors);
    return result.unit;
  }
}
