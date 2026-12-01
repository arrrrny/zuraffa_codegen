/// Appends a method into an existing class body, non-destructively.
library;

import '../ast_modifier.dart';
import '../file_parser.dart';
import '../node_finder.dart';
import 'append_strategy.dart';

/// Inserts [methodSource] into class [className] unless a method named
/// [methodName] is already declared there.
class MethodAppendStrategy implements AppendStrategy {
  /// The target class to add the method to.
  final String className;

  /// The method name used for the idempotency check.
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
    final cls = NodeFinder.findClass(FileParser.parseString(source), className);
    if (cls != null && NodeFinder.findMethod(cls, methodName) != null) {
      return source;
    }
    return AstModifier.addMethod(source, className, methodSource);
  }
}
