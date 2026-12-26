import 'package:analyzer/dart/ast/ast.dart';

/// Shared API-comparison helpers for the `zuraffa_bootstrap` split tests.
///
/// The single-file and root+part suites both parse emitted libraries and
/// compare their public surface; these primitives live here once so the two
/// suites cannot drift (#1884 review nit). Constructors are excluded — the
/// single full ctor and the split forwarding ctor carry the same parameters
/// by construction and are private, and the end-to-end test exercises them.

bool _isPublicMember(String name) => !name.startsWith('_');

/// The public members (fields and methods, with static flag) of a class as
/// `field [static ]Name` / `method [static ]Name` entries. Analyzer 14
/// accessors: `ClassDeclaration.body.members`,
/// `FieldDeclaration.fields.variables`, `MethodDeclaration.parameters`.
Set<String> bootstrapMembersOfClass(ClassDeclaration c) {
  final out = <String>{};
  for (final m in c.body.members) {
    if (m is FieldDeclaration) {
      for (final v in m.fields.variables) {
        if (_isPublicMember(v.name.lexeme)) {
          out.add('field ${m.isStatic ? 'static ' : ''}${v.name.lexeme}');
        }
      }
    } else if (m is MethodDeclaration) {
      if (_isPublicMember(m.name.lexeme)) {
        out.add('method ${m.isStatic ? 'static ' : ''}${m.name.lexeme}');
      }
    }
  }
  return out;
}

Set<String> bootstrapMembersOfMixin(MixinDeclaration m) {
  final out = <String>{};
  for (final member in m.body.members) {
    if (member is MethodDeclaration && _isPublicMember(member.name.lexeme)) {
      out.add(
        'method ${member.isStatic ? 'static ' : ''}${member.name.lexeme}',
      );
    }
  }
  return out;
}

ClassDeclaration? bootstrapClassNamed(CompilationUnit u, String name) {
  for (final d in u.declarations) {
    if (d is ClassDeclaration && d.namePart.typeName.lexeme == name) return d;
  }
  return null;
}

MixinDeclaration? bootstrapMixinNamed(CompilationUnit u, String name) {
  for (final d in u.declarations) {
    if (d is MixinDeclaration && d.name.lexeme == name) return d;
  }
  return null;
}

/// Whether [u] declares a top-level function named [name] (the #1866 part's
/// private `_runBootstrap`, which is not a class or mixin).
bool bootstrapHasTopLevelFunction(CompilationUnit u, String name) {
  for (final d in u.declarations) {
    if (d is FunctionDeclaration && d.name.lexeme == name) return true;
  }
  return false;
}
