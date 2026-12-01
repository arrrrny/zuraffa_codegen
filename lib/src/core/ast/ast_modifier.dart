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
    final offset = _importInsertionOffset(source, unit);
    return _insert(source, offset, '\n$directive\n');
  }

  /// Inserts [directive] (an export) into [source] unless it is already present.
  static String addExport(String source, String directive) {
    final unit = FileParser.parseString(source);
    final uri = _directiveUri(directive);
    if (uri != null && NodeFinder.hasExport(unit, uri)) return source;
    final offset = _exportInsertionOffset(source, unit);
    return _insert(source, offset, '\n$directive\n');
  }

  /// Inserts [methodSource] as a new member of class [className] in [source].
  ///
  /// Idempotent by member identity: when the class already declares a member
  /// with the same name (a method, or a constructor including its optional
  /// `.named` suffix), [source] is returned unchanged. The new member is
  /// spliced in just before the class's closing brace, so every existing
  /// member is kept.
  static String addMethod(
    String source,
    String className,
    String methodSource,
  ) {
    final unit = FileParser.parseString(source);
    final cls = NodeFinder.findClass(unit, className);
    if (cls == null) return source;
    final key = _memberKey(methodSource);
    if (key != null && _classHasMember(cls, key)) return source;
    final body = cls.body;
    final closeBrace = body.offset + body.length - 1;
    final indent = _memberIndent(cls, source);
    final member = '\n${_indentMember(methodSource, indent)}\n';
    return _insert(source, closeBrace, member);
  }

  // --- internals -------------------------------------------------------------

  static String _insert(String source, int offset, String text) {
    final at = offset.clamp(0, source.length);
    return '${source.substring(0, at)}$text${source.substring(at)}';
  }

  // The import offset never crosses an export or part directive: it anchors at
  // the last import, else the library directive, else the leading comment block.
  static int _importInsertionOffset(String source, CompilationUnit unit) {
    int? lastImport;
    for (final directive in unit.directives) {
      if (directive is ImportDirective) lastImport = directive.end;
    }
    if (lastImport != null) return lastImport;
    final library = _libraryOffset(unit);
    if (library != null) return library;
    return _headerAnchor(source);
  }

  // The export offset never crosses a part directive: it anchors at the last
  // export, else the last import, else the library directive, else the header.
  static int _exportInsertionOffset(String source, CompilationUnit unit) {
    int? lastExport;
    int? lastImport;
    for (final directive in unit.directives) {
      if (directive is ExportDirective) lastExport = directive.end;
      if (directive is ImportDirective) lastImport = directive.end;
    }
    if (lastExport != null) return lastExport;
    if (lastImport != null) return lastImport;
    final library = _libraryOffset(unit);
    if (library != null) return library;
    return _headerAnchor(source);
  }

  static int? _libraryOffset(CompilationUnit unit) {
    for (final directive in unit.directives) {
      if (directive is LibraryDirective) return directive.end;
    }
    return null;
  }

  /// End of the leading license/comment block, so an inserted directive lands
  /// below the header rather than above it. Stops before the first
  /// documentation comment (`///`, `/**`) or code token.
  static int _headerAnchor(String source) {
    final len = source.length;
    var i = 0;
    while (i < len) {
      final c = source[i];
      if (c == ' ' || c == '\t' || c == '\n' || c == '\r') {
        i++;
        continue;
      }
      final docLine =
          c == '/' &&
          i + 2 < len &&
          source[i + 1] == '/' &&
          source[i + 2] == '/';
      if (docLine) break;
      final blockDoc =
          c == '/' &&
          i + 2 < len &&
          source[i + 1] == '*' &&
          source[i + 2] == '*';
      if (blockDoc) break;
      if (c == '/' && i + 1 < len && source[i + 1] == '*') {
        final end = source.indexOf('*/', i + 2);
        if (end < 0) break;
        i = end + 2;
        continue;
      }
      if (c == '/' && i + 1 < len && source[i + 1] == '/') {
        final newline = source.indexOf('\n', i);
        if (newline < 0) break;
        i = newline + 1;
        continue;
      }
      break;
    }
    return i;
  }

  static String? _directiveUri(String directive) {
    final unit = FileParser.parseString(directive);
    for (final node in unit.directives) {
      if (node is ImportDirective) return node.uri.stringValue;
      if (node is ExportDirective) return node.uri.stringValue;
    }
    return null;
  }

  /// A stable identity for the member [methodSource] declares — a method name,
  /// or a constructor's class name plus its optional `.named` suffix — or
  /// `null` when the source does not parse into a recognizable member.
  static String? _memberKey(String methodSource) {
    final wrapped = 'class __ZcgProbe { $methodSource }';
    final unit = FileParser.parseString(wrapped);
    for (final decl in unit.declarations) {
      if (decl is! ClassDeclaration) continue;
      for (final member in decl.body.members) {
        final key = _keyOfMember(member);
        if (key != null) return key;
      }
    }
    return null;
  }

  static String? _keyOfMember(ClassMember member) {
    if (member is MethodDeclaration) return 'method:${member.name.lexeme}';
    if (member is ConstructorDeclaration) {
      final class_ = member.typeName?.name ?? '';
      final named = member.name?.lexeme;
      return 'ctor:$class_${named != null ? ".$named" : ''}';
    }
    if (member is FieldDeclaration) {
      final variables = member.fields.variables;
      return variables.isEmpty ? null : 'field:${variables.first.name.lexeme}';
    }
    return null;
  }

  static bool _classHasMember(ClassDeclaration cls, String key) {
    for (final member in cls.body.members) {
      if (_keyOfMember(member) == key) return true;
    }
    return false;
  }

  /// The indentation of the class's existing members, so a spliced member lines
  /// up with them instead of a hardcoded two-space column.
  static String _memberIndent(ClassDeclaration cls, String source) {
    for (final member in cls.body.members) {
      final start = member.offset;
      final lineStart = source.lastIndexOf('\n', start - 1) + 1;
      final prefix = source.substring(lineStart, start);
      if (prefix.trim().isEmpty) return prefix;
    }
    return '  ';
  }

  /// Indents only the member's first (structural) line to [indent]; the
  /// remaining lines are spliced verbatim so the contents of a multi-line
  /// string literal keep their internal layout.
  static String _indentMember(String member, String indent) => '$indent$member';
}
