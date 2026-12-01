/// Stage 1–2 of the DDA pipeline: scan Dart sources for decorator usage.
///
/// The scanner reads a compilation unit through `package:analyzer` (via the
/// kernel's [FileParser]) — never reflection, never a regex over source — and
/// returns one [DecoratorAST] per annotated class. Generated parts (`*.g.dart`,
/// `*.zfa.dart`, `*.zorphy.dart`) and non-Dart files are skipped so a re-run is
/// idempotent.
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Scans Dart source for the DDA decorators.
class AstScanner {
  const AstScanner({this.annotations = defaultDdaAnnotations});

  /// The decorator names a scan looks for.
  final Set<String> annotations;

  /// Every decorator the DDA compiler understands.
  static const Set<String> defaultDdaAnnotations = <String>{
    'Repository',
    'Datasource',
    'Service',
    'Provider',
    'ZfaRoute',
    'Cacheable',
    'CacheInvalidate',
    'Auth',
    'Retry',
    'TrackEvent',
  };

  /// Scans [source] and returns one node per annotated class.
  List<DecoratorAST> scan(String source) {
    final unit = FileParser.parseString(source);
    final nodes = <DecoratorAST>[];
    for (final declaration in unit.declarations) {
      if (declaration is! ClassDeclaration) continue;
      final decorators = _decoratorsOf(declaration);
      if (decorators.isEmpty) continue;
      nodes.add(
        DecoratorAST(
          name: declaration.namePart.typeName.lexeme,
          decorators: decorators,
          fields: _fieldsOf(declaration),
        ),
      );
    }
    return nodes;
  }

  /// Reads [path] through [fileSystem] and scans it.
  Future<List<DecoratorAST>> scanFile(
    FileSystem fileSystem,
    String path,
  ) async => scan(await fileSystem.read(path));

  /// Scans every non-generated `.dart` file under [directory].
  Future<List<DecoratorAST>> scanDirectory(
    FileSystem fileSystem,
    String directory,
  ) async {
    final nodes = <DecoratorAST>[];
    final paths = await fileSystem.list(directory, recursive: true)
      ..sort();
    for (final path in paths) {
      if (!_isScannable(path)) continue;
      nodes.addAll(await scanFile(fileSystem, path));
    }
    return nodes;
  }

  bool _isScannable(String path) =>
      path.endsWith('.dart') && !_isGenerated(path);

  bool _isGenerated(String path) =>
      path.endsWith('.g.dart') ||
      path.endsWith('.zfa.dart') ||
      path.endsWith('.zorphy.dart');

  List<DecoratorAnnotation> _decoratorsOf(ClassDeclaration declaration) {
    final result = <DecoratorAnnotation>[];
    for (final annotation in declaration.metadata) {
      final name = annotation.name.name;
      if (!annotations.contains(name)) continue;
      result.add(
        DecoratorAnnotation(name: name, arguments: _argumentsOf(annotation)),
      );
    }
    return result;
  }

  Map<String, Object?> _argumentsOf(Annotation annotation) {
    final arguments = annotation.arguments?.arguments;
    if (arguments == null) return const <String, Object?>{};
    final result = <String, Object?>{};
    for (final argument in arguments) {
      final value = _literalValue(argument.argumentExpression);
      if (argument is NamedArgument) {
        result[argument.name.lexeme] = value;
      } else {
        result[DecoratorAnnotation.positionalKey] = value;
      }
    }
    return result;
  }

  /// The literal value of [expression], or null when it is not a literal.
  ///
  /// A non-literal argument (e.g. `@ZfaRoute(path: someConst)`) yields null so
  /// the consuming plugin falls back to its documented default instead of
  /// stringifying the expression source into malformed output.
  Object? _literalValue(Expression expression) => switch (expression) {
    BooleanLiteral(value: final value) => value,
    StringLiteral(stringValue: final value?) => value,
    IntegerLiteral(value: final value) => value,
    DoubleLiteral(value: final value) => value,
    _ => null,
  };

  List<DecoratorField> _fieldsOf(ClassDeclaration declaration) {
    final fields = <DecoratorField>[];
    for (final member in declaration.body.members) {
      if (member is! FieldDeclaration) continue;
      final type = member.fields.type?.toSource() ?? 'dynamic';
      for (final variable in member.fields.variables) {
        fields.add(DecoratorField(name: variable.name.lexeme, type: type));
      }
    }
    return fields;
  }
}
