/// Offset-based helpers over an `analyzer` compilation unit.
///
/// Everything here is read-only: it recovers exact source slices and inspects
/// declaration structure without mutating the tree, which is what the
/// non-destructive [AstModifier] builds its insertions on top of.
library;

import 'package:analyzer/dart/ast/ast.dart';

/// Static helpers for reading structure and source text out of a parsed unit.
abstract final class AstHelper {
  /// The exact slice of [source] that [node] was parsed from.
  ///
  /// Uses the node's `offset`/`length` (and `end` as a fallback), so the
  /// returned text is byte-identical to the input — comments and whitespace
  /// included.
  static String sourceOf(AstNode node, String source) {
    final start = node.offset;
    final end = start + node.length;
    if (start >= end) return '';
    if (start < 0 || end > source.length) {
      return source.substring(
        start.clamp(0, source.length),
        end.clamp(0, source.length),
      );
    }
    return source.substring(start, end);
  }

  /// The offset just past [node]'s last character.
  static int endOffset(AstNode node) => node.offset + node.length;

  /// Every top-level class declaration in [unit], in source order.
  static List<ClassDeclaration> classes(CompilationUnit unit) =>
      unit.declarations.whereType<ClassDeclaration>().toList();

  /// The first top-level class named [name], or `null`.
  static ClassDeclaration? classNamed(CompilationUnit unit, String name) {
    for (final cls in classes(unit)) {
      if (cls.namePart.typeName.lexeme == name) return cls;
    }
    return null;
  }
}
