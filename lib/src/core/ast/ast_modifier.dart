/// Non-destructive, offset-based source modification.
///
/// Every method parses the current source, decides whether the change is still
/// needed (idempotency), computes an exact `analyzer` insertion offset, and
/// splices the new text in — leaving every user-written method, comment and
/// blank line byte-identical. Nothing here round-trips through a printer, so
/// formatting the user did not ask to change is preserved.
library;

import 'package:analyzer/dart/ast/ast.dart';

import 'file_parser.dart';
import 'node_finder.dart';

/// Offset-splicing edits over Dart source text.
abstract final class AstModifier {
  /// Inserts [directive] (an import) into [source] unless it is already present.
  ///
  /// The directive lands after the last existing import — or after the library
  /// directive, or at the top of the file when there is neither — so the import
  /// block stays contiguous.
  static String addImport(String source, String directive) {
    final unit = FileParser.parseString(source);
    final uri = _directiveUri(directive);
    if (uri != null && NodeFinder.hasImport(unit, uri)) return source;
    final offset = _importInsertionOffset(unit);
    return _insert(source, offset, directive);
  }

  /// Inserts [directive] (an export) into [source] unless it is already present.
  static String addExport(String source, String directive) {
    final unit = FileParser.parseString(source);
    final uri = _directiveUri(directive);
    if (uri != null && NodeFinder.hasExport(unit, uri)) return source;
    final offset = _exportInsertionOffset(unit);
    return _insert(source, offset, directive);
  }

  /// Inserts [methodSource] as a new member of class [className] in [source].
  ///
  /// Idempotent by method name: when the class already declares a method with
  /// the same name, [source] is returned unchanged. The new member is spliced in
  /// just before the class's closing brace, so every existing member is kept.
  static String addMethod(
    String source,
    String className,
    String methodSource,
  ) {
    final unit = FileParser.parseString(source);
    final cls = NodeFinder.findClass(unit, className);
    if (cls == null) return source;
    final name = _methodName(methodSource);
    if (name != null && NodeFinder.findMethod(cls, name) != null) return source;
    final body = cls.body;
    final closeBrace = body.offset + body.length - 1;
    final member = '\n${_indentMember(methodSource)}\n';
    return _insert(source, closeBrace, member);
  }

  // --- internals -------------------------------------------------------------

  static String _insert(String source, int offset, String text) {
    final at = offset.clamp(0, source.length);
    return '${source.substring(0, at)}$text${source.substring(at)}';
  }

  static int _importInsertionOffset(CompilationUnit unit) {
    int? lastImport;
    for (final directive in unit.directives) {
      if (directive is ImportDirective) {
        lastImport = directive.end;
      }
    }
    if (lastImport != null) return lastImport;
    return _afterLeadingDirectives(unit);
  }

  static int _exportInsertionOffset(CompilationUnit unit) {
    int? lastExport;
    int? lastImport;
    for (final directive in unit.directives) {
      if (directive is ExportDirective) lastExport = directive.end;
      if (directive is ImportDirective) lastImport = directive.end;
    }
    if (lastExport != null) return lastExport;
    if (lastImport != null) return lastImport;
    return _afterLeadingDirectives(unit);
  }

  /// End of the last leading non-declaration directive (library/part-of), or 0.
  static int _afterLeadingDirectives(CompilationUnit unit) {
    var offset = 0;
    for (final directive in unit.directives) {
      offset = directive.end;
    }
    return offset;
  }

  static String? _directiveUri(String directive) {
    final unit = FileParser.parseString(directive);
    for (final node in unit.directives) {
      if (node is ImportDirective) return node.uri.stringValue;
      if (node is ExportDirective) return node.uri.stringValue;
    }
    return null;
  }

  /// The declared name of the first method in [methodSource], or `null`.
  static String? _methodName(String methodSource) {
    final wrapped = 'class __ZcgProbe { $methodSource }';
    final unit = FileParser.parseString(wrapped);
    for (final decl in unit.declarations) {
      if (decl is! ClassDeclaration) continue;
      for (final member in decl.body.members) {
        if (member is MethodDeclaration) return member.name.lexeme;
      }
    }
    return null;
  }

  /// Re-indents [member] to the conventional two-space class-body column so
  /// spliced code lines up with the surrounding members.
  static String _indentMember(String member) {
    const indent = '  ';
    return member
        .split('\n')
        .map((line) => line.isEmpty ? line : '$indent$line')
        .join('\n');
  }
}
