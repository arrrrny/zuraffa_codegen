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
    final unit = FileParser.parseStrict(source);
    final uri = _directiveUri(directive);
    if (uri != null && NodeFinder.hasImport(unit, uri)) return source;
    final offset = _importInsertionOffset(source, unit);
    return _insertDirective(source, offset, directive);
  }

  /// Inserts [directive] (an export) into [source] unless it is already present.
  static String addExport(String source, String directive) {
    final unit = FileParser.parseStrict(source);
    final uri = _directiveUri(directive);
    if (uri != null && NodeFinder.hasExport(unit, uri)) return source;
    final offset = _exportInsertionOffset(source, unit);
    return _insertDirective(source, offset, directive);
  }

  /// Inserts [methodSource] as a new member of class [className] in [source].
  ///
  /// Idempotent by member identity: when the class already declares a member
  /// with the same identity (a method, getter, setter or operator by name, a
  /// constructor including its optional `.named` suffix, or a field variable),
  /// [source] is returned unchanged. The new member is spliced into the class
  /// body, so every existing member is kept.
  static String addMethod(
    String source,
    String className,
    String methodSource,
  ) {
    final unit = FileParser.parseStrict(source);
    final cls = NodeFinder.findClass(unit, className);
    if (cls == null) return source;
    final keys = _memberKeys(methodSource, className);
    if (keys.isNotEmpty && _classHasMember(cls, keys)) return source;
    final indent = _memberIndent(cls, source);
    final member = _indentMember(methodSource, indent);
    final body = cls.body;
    if (body is BlockClassBody) {
      return _insert(source, body.rightBracket.offset, '\n$member\n');
    }
    // `class Foo;` parses with an EmptyClassBody whose only character is `;`.
    // Splicing before it yields `class Foo\n  void m() {}\n;`, which is not
    // valid Dart, so the shorthand body is converted to a block body instead.
    final semicolon = body.offset;
    final head = source.substring(0, semicolon);
    final sep = head.endsWith(' ') || head.endsWith('\t') ? '' : ' ';
    return '$head$sep{\n$member\n}${source.substring(semicolon + 1)}';
  }

  // --- internals -------------------------------------------------------------

  static String _insert(String source, int offset, String text) {
    final at = offset.clamp(0, source.length);
    return '${source.substring(0, at)}$text${source.substring(at)}';
  }

  /// Splices [directive] at [offset] with exactly the line breaks it needs:
  /// none before it at the start of the file, one after it, and never a second
  /// one where the surrounding text already ends a line. The breaks follow the
  /// file's own ending style, so a CRLF file stays CRLF.
  static String _insertDirective(String source, int offset, String directive) {
    final at = offset.clamp(0, source.length);
    final lineBreak = _lineBreakNear(source, at);
    final leading = at > 0 && source[at - 1] != '\n' ? lineBreak : '';
    final trailing =
        at < source.length && (source[at] == '\n' || source[at] == '\r')
        ? ''
        : lineBreak;
    return _insert(source, at, '$leading$directive$trailing');
  }

  /// The line-ending style in use at [at]: CRLF when the nearest line break is
  /// CRLF, LF otherwise.
  static String _lineBreakNear(String source, int at) {
    if (at < source.length && source[at] == '\r') return '\r\n';
    if (at <= 0) return '\n';
    final previous = source.lastIndexOf('\n', at - 1);
    if (previous > 0 && source[previous - 1] == '\r') return '\r\n';
    return '\n';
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
        if (newline < 0) {
          // A trailing line comment with no final newline: the header runs
          // to the end of the file, so the anchor is the end itself.
          i = len;
          break;
        }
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

  /// Every stable identity the member [methodSource] declares, or an empty set
  /// when the source does not parse into a recognizable member.
  ///
  /// Wrapped in [className] — the class the member is being added to — because
  /// a named or canonical constructor must name its enclosing class; parsing
  /// the member under a probe class name would reject `User.named` as a syntax
  /// error under the strict parser.
  static Set<String> _memberKeys(String methodSource, String className) {
    final wrapped = 'class $className { $methodSource }';
    final unit = FileParser.parseStrict(wrapped);
    for (final decl in unit.declarations) {
      if (decl is! ClassDeclaration) continue;
      for (final member in decl.body.members) {
        final keys = _keysOfMember(member);
        if (keys.isNotEmpty) return keys;
      }
    }
    return const {};
  }

  /// A getter, setter, operator and method sharing a name are distinct
  /// identities, and a field declares one identity per variable (`int a, b;`).
  static Set<String> _keysOfMember(ClassMember member) {
    if (member is MethodDeclaration) {
      final name = member.name.lexeme;
      if (member.isGetter) return {'getter:$name'};
      if (member.isSetter) return {'setter:$name'};
      if (member.isOperator) return {'operator:$name'};
      return {'method:$name'};
    }
    if (member is ConstructorDeclaration) {
      final class_ = member.typeName?.name ?? '';
      final named = member.name?.lexeme;
      return {'ctor:$class_${named != null ? ".$named" : ''}'};
    }
    if (member is FieldDeclaration) {
      return {
        for (final variable in member.fields.variables)
          'field:${variable.name.lexeme}',
      };
    }
    return const {};
  }

  static bool _classHasMember(ClassDeclaration cls, Set<String> keys) {
    for (final member in cls.body.members) {
      if (_keysOfMember(member).any(keys.contains)) return true;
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

  /// Indents every non-empty line of [member] to [indent], so a multi-line
  /// member lines up with the class's existing members; blank lines stay
  /// blank so the member's internal layout is preserved exactly.
  static String _indentMember(String member, String indent) {
    return member
        .split('\n')
        .map((line) => line.trim().isEmpty ? line : '$indent$line')
        .join('\n');
  }
}
