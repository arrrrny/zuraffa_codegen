/// Structural queries over a parsed compilation unit.
///
/// Read-only lookups — find a class, a method, an import or an export — used by
/// the modifier and executor to decide whether an insertion is still needed
/// (the idempotency check) and where it belongs.
library;

import 'package:analyzer/dart/ast/ast.dart';

/// Named lookups over a [CompilationUnit] and its declarations.
abstract final class NodeFinder {
  /// The first top-level class named [name], or `null`.
  static ClassDeclaration? findClass(CompilationUnit unit, String name) {
    for (final decl in unit.declarations) {
      if (decl is ClassDeclaration && decl.namePart.typeName.lexeme == name) {
        return decl;
      }
    }
    return null;
  }

  /// The first method on [cls] named [name], or `null`.
  static MethodDeclaration? findMethod(ClassDeclaration cls, String name) {
    for (final member in cls.body.members) {
      if (member is MethodDeclaration && member.name.lexeme == name) {
        return member;
      }
    }
    return null;
  }

  /// The first field declaration on [cls] declaring a field named [name].
  static FieldDeclaration? findField(ClassDeclaration cls, String name) {
    for (final member in cls.body.members) {
      if (member is FieldDeclaration) {
        for (final field in member.fields.variables) {
          if (field.name.lexeme == name) return member;
        }
      }
    }
    return null;
  }

  /// Whether [unit] already imports [uri].
  static bool hasImport(CompilationUnit unit, String uri) {
    for (final directive in unit.directives) {
      if (directive is ImportDirective && directive.uri.stringValue == uri) {
        return true;
      }
    }
    return false;
  }

  /// Whether [unit] already exports [uri].
  static bool hasExport(CompilationUnit unit, String uri) {
    for (final directive in unit.directives) {
      if (directive is ExportDirective && directive.uri.stringValue == uri) {
        return true;
      }
    }
    return false;
  }
}
