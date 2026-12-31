/// Appends a method into an existing class body, non-destructively.
library;

import '../ast_modifier.dart';
import 'append_strategy.dart';

/// Inserts [methodSource] into class [className] unless a member of the same
/// kind and name is already declared there.
class MethodAppendStrategy implements AppendStrategy {
  /// The target class to add the method to.
  final String className;

  /// The member name used for the identity check.
  final String methodName;

  /// The method source to splice in (e.g. `'int age() => 1;'`).
  final String methodSource;

  /// Creates a method-append strategy.
  const MethodAppendStrategy({
    required this.className,
    required this.methodName,
    required this.methodSource,
  });

  @override
  String apply(String source) {
    // Delegate to AstModifier.addMethod so the idempotency check keys members
    // by their real identity — a getter, setter, method and constructor of the
    // same name are distinct — instead of a flat name lookup that matched
    // getters and silently skipped a same-named setter.
    return AstModifier.addMethod(source, className, methodSource);
  }
}
