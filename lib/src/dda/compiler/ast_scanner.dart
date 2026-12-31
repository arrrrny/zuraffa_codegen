/// Stage 1–2 of the DDA pipeline: scan Dart sources for decorator usage.
///
/// The scanner reads a compilation unit through `package:analyzer` (via the
/// kernel's [FileParser]) — never reflection, never a regex over source — and
/// returns one [DecoratorAST] per annotated class. Generated parts (`*.g.dart`,
/// `*.zfa.dart`, `*.zorphy.dart`) and non-Dart files are skipped so a re-run is
/// idempotent.
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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
    'ZfaDurableTask',
    'ZfaPhase',
  };

  /// Scans [source] and returns one node per annotated class.
  ///
  /// [origin] is the source path, recorded on every node so a later emitter
  /// can import the library it generates for.
  List<DecoratorAST> scan(String source, {String? origin}) {
    final unit = FileParser.parseString(source);
    // One unmodifiable table for every node of the unit: the model is
    // immutable, so a consumer can never mutate what its siblings see.
    final imports = List<DecoratorImport>.unmodifiable(_importsOf(unit));
    final nodes = <DecoratorAST>[];
    for (final declaration in unit.declarations) {
      if (declaration is EnumDeclaration ||
          declaration is MixinDeclaration ||
          declaration is ExtensionTypeDeclaration) {
        final decorators = _decoratorsOf(declaration.metadata);
        if (decorators.isNotEmpty) {
          throw ZfaMisuseError(
            '${_declarationName(declaration)} is annotated with '
            '${decorators.map((d) => d.name).join(', ')} but the DDA scanner '
            'only supports annotated classes',
            fixHint:
                'move the annotation to a class, or remove it — a '
                'decorated ${declaration.runtimeType} is not emitted today',
          );
        }
        continue;
      }
      if (declaration is! ClassDeclaration) continue;
      final decorators = _decoratorsOf(declaration.metadata);
      if (decorators.isEmpty) continue;
      nodes.add(
        DecoratorAST(
          name: declaration.namePart.typeName.lexeme,
          decorators: decorators,
          fields: _fieldsOf(declaration),
          methods: _methodsOf(declaration),
          origin: origin,
          imports: imports,
        ),
      );
    }
    return nodes;
  }

  /// The compilation unit's import table, in source order.
  ///
  /// Only imports are recorded: an export makes names visible to importers of
  /// this library, never to this library itself, so it cannot contribute a
  /// type the annotated source references.
  List<DecoratorImport> _importsOf(CompilationUnit unit) {
    final imports = <DecoratorImport>[];
    for (final directive in unit.directives) {
      if (directive is! ImportDirective) continue;
      final uri = directive.uri.stringValue;
      if (uri == null) continue;
      final shown = <String>[];
      final hidden = <String>[];
      for (final combinator in directive.combinators) {
        switch (combinator) {
          case ShowCombinator():
            shown.addAll(combinator.shownNames.map((name) => name.name));
          case HideCombinator():
            hidden.addAll(combinator.hiddenNames.map((name) => name.name));
        }
      }
      imports.add(
        DecoratorImport(
          uri: uri,
          prefix: directive.prefix?.name,
          shown: shown,
          hidden: hidden,
        ),
      );
    }
    return imports;
  }

  /// Reads [path] through [fileSystem] and scans it.
  Future<List<DecoratorAST>> scanFile(
    FileSystem fileSystem,
    String path,
  ) async => scan(await fileSystem.read(path), origin: path);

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

  List<DecoratorAnnotation> _decoratorsOf(List<Annotation> metadata) {
    final result = <DecoratorAnnotation>[];
    for (final annotation in metadata) {
      final name = _simpleAnnotationName(annotation.name);
      if (!annotations.contains(name)) continue;
      result.add(
        DecoratorAnnotation(name: name, arguments: _argumentsOf(annotation)),
      );
    }
    return result;
  }

  /// The simple name of [expression] with any import prefix stripped, so a
  /// prefixed annotation (`@zfa.ZfaRoute`) is recognized identically to an
  /// unprefixed one (`@ZfaRoute`), and a longer dotted chain
  /// (`a.b.ZfaRoute`) resolves to its rightmost segment (issue #2288).
  String _simpleAnnotationName(Expression expression) {
    if (expression is SimpleIdentifier) return expression.name;
    if (expression is PrefixedIdentifier) return expression.identifier.name;
    final source = expression.toSource();
    final dot = source.lastIndexOf('.');
    return dot == -1 ? source : source.substring(dot + 1);
  }

  /// The source name of a non-class declaration, for the diagnosis message
  /// (enum/extension type expose `namePart`, mixin exposes a `Token` name).
  String _declarationName(CompilationUnitMember declaration) {
    if (declaration is EnumDeclaration) {
      return declaration.namePart.typeName.lexeme;
    }
    if (declaration is MixinDeclaration) {
      return declaration.name.lexeme;
    }
    if (declaration is ExtensionTypeDeclaration) {
      return declaration.namePart.typeName.lexeme;
    }
    return declaration.runtimeType.toString();
  }

  Map<String, Object?> _argumentsOf(Annotation annotation) =>
      _argumentsFrom(annotation.arguments?.arguments);

  Map<String, Object?> _argumentsFrom(List<Argument>? arguments) {
    if (arguments == null) return const <String, Object?>{};
    final result = <String, Object?>{};
    var positionalIndex = 0;
    for (final argument in arguments) {
      final value = _argumentValue(argument.argumentExpression);
      if (argument is NamedArgument) {
        result[argument.name.lexeme] = value;
      } else {
        result[DecoratorAnnotation.positionalKeyFor(positionalIndex)] = value;
        positionalIndex++;
      }
    }
    return result;
  }

  /// The literal value of [expression], or null when it is not a literal.
  ///
  /// A non-literal argument (e.g. `@ZfaRoute(path: someConst)`) yields null so
  /// the consuming plugin falls back to its documented default instead of
  /// stringifying the expression source into malformed output. The same
  /// fail-closed rule covers a list: one non-literal element makes the whole
  /// list null, never a truncated list that looks complete.
  ///
  /// A nested constructor invocation (`ZfaTaskRetryPolicy(maxAttempts: 3)`)
  /// is kept structured as a [DecoratorInvocation], and a bare identifier
  /// (`backoff: retryBackoff`) as a [DecoratorIdentifier]: a policy declared
  /// on the annotation must survive the scan to be re-emitted.
  ///
  /// A list element is decoded by [_plainLiteralValue], never by this method:
  /// an invocation inside a list would otherwise turn a non-literal element
  /// into a structured value and truncate the list instead of failing closed.
  Object? _literalValue(Expression expression) => switch (expression) {
    InstanceCreationExpression(
      constructorName: final constructorName,
      argumentList: final argumentList,
    ) =>
      DecoratorInvocation(
        name: constructorName.type.name.lexeme,
        constructor: constructorName.name?.name,
        arguments: _invocationArguments(argumentList.arguments),
      ),
    // An unresolved `Policy(...)` / `Policy.named(...)` parses as a method
    // invocation: the scanner never resolves types, so it reads both shapes.
    MethodInvocation(
      target: final target,
      methodName: final methodName,
      argumentList: final argumentList,
    ) =>
      target is SimpleIdentifier
          ? DecoratorInvocation(
              name: target.name,
              constructor: methodName.name,
              arguments: _invocationArguments(argumentList.arguments),
            )
          : DecoratorInvocation(
              name: methodName.name,
              arguments: _invocationArguments(argumentList.arguments),
            ),
    _ => _plainLiteralValue(expression),
  };

  /// The literal value of [expression] with no invocation decoding and no
  /// bare-identifier decoding: this is the rule [_listValue] applies to each
  /// element, and a list stays all-or-nothing. Accepted: plain literals
  /// (including nested lists), unary-minus numeric literals (`-1`, `-0.5`),
  /// and qualified references (`Duration.zero`). Rejected (null, so a list
  /// holding one is null): constructor/method invocations and bare
  /// identifiers — a non-literal element never truncates a list silently
  /// (issue #2288 adds the two accepted forms above).
  Object? _plainLiteralValue(Expression expression) => switch (expression) {
    BooleanLiteral(value: final value) => value,
    StringLiteral(stringValue: final value?) => value,
    IntegerLiteral(value: final value) => value,
    DoubleLiteral(value: final value) => value,
    NullLiteral() => null,
    SymbolLiteral(components: final components) => DecoratorSymbol(
      components.map((component) => component.lexeme).join('.'),
    ),
    ListLiteral(elements: final elements) => _listValue(elements),
    ParenthesizedExpression(expression: final inner) => _plainLiteralValue(
      inner,
    ),
    // A qualified reference (`Duration.zero`, `zfa.someConst`) is a stable
    // reference, not a literal: keep it structured so a consumer re-emits
    // the dotted name instead of flattening it to null (issue #2288).
    PrefixedIdentifier() => DecoratorIdentifier(expression.toSource()),
    // A unary minus over a numeric literal is the signed number itself
    // (`-1` -> -1, `-0.5` -> -0.5); any other prefix (`~5`, `!flag`) stays
    // null so the fail-closed rule holds (issue #2288).
    PrefixExpression(operator: final operator, operand: final operand)
        when operator.type == TokenType.MINUS =>
      _negatedNumeric(operand),
    _ => null,
  };

  /// The negation of a numeric [operand] (`1` -> `-1`, `0.5` -> `-0.5`), or
  /// null when [operand] is not a numeric literal, so a non-numeric prefix
  /// (`~5`, `!flag`) fails closed instead of being misread.
  Object? _negatedNumeric(Expression operand) {
    if (operand is IntegerLiteral || operand is DoubleLiteral) {
      final parsed = num.tryParse(operand.toSource());
      return parsed == null ? null : -parsed;
    }
    return null;
  }

  /// The value of a top-level argument expression: a plain literal, a bare
  /// identifier ([DecoratorIdentifier]) or a unary-signed numeric literal
  /// (`-1`, `+2`), in addition to the invocation shapes [_literalValue]
  /// already decodes.
  ///
  /// A list element is never decoded here — [_listValue] stays all-or-nothing
  /// strict, so `[#kept, someConst]` is still null, not a partial list.
  Object? _argumentValue(Expression expression) => switch (expression) {
    SimpleIdentifier(name: final name) => DecoratorIdentifier(name),
    PrefixExpression(operator: final operator, operand: final operand) =>
      _signedNumeric(operator, operand),
    _ => _literalValue(expression),
  };

  /// The magnitude of a unary-signed numeric literal, negated for `-` and
  /// kept for `+`; null for any other operand or operator, so the caller
  /// fails closed to "not a literal" instead of guessing.
  Object? _signedNumeric(Token operator, Expression operand) {
    final inner = switch (operand) {
      ParenthesizedExpression(expression: final parenthesized) => parenthesized,
      final expression => expression,
    };
    final num? magnitude = switch (inner) {
      IntegerLiteral(value: final value) => value,
      DoubleLiteral(value: final value) => value,
      _ => null,
    };
    if (magnitude == null) return null;
    return switch (operator.type) {
      TokenType.MINUS => -magnitude,
      TokenType.PLUS => magnitude,
      _ => null,
    };
  }

  /// The arguments of a constructor invocation, decoded like an annotation's
  /// plus the bare identifier a policy references (`backoff: retryBackoff`).
  Map<String, Object?> _invocationArguments(List<Argument> arguments) {
    final result = <String, Object?>{};
    var positionalIndex = 0;
    for (final argument in arguments) {
      final value = _argumentValue(argument.argumentExpression);
      if (argument is NamedArgument) {
        result[argument.name.lexeme] = value;
      } else {
        result[DecoratorAnnotation.positionalKeyFor(positionalIndex)] = value;
        positionalIndex++;
      }
    }
    return result;
  }

  /// The decoded elements of a list literal, or null when any element is not
  /// a plain literal expression.
  List<Object?>? _listValue(List<CollectionElement> elements) {
    final values = <Object?>[];
    for (final element in elements) {
      if (element is! Expression) return null;
      final value = _plainLiteralValue(element);
      // A null element is ambiguous with a non-literal one (both decode to
      // null), so only an explicit `null` literal is accepted as null.
      if (value == null && element is! NullLiteral) return null;
      values.add(value);
    }
    return values;
  }

  List<DecoratorMethod> _methodsOf(ClassDeclaration declaration) {
    final methods = <DecoratorMethod>[];
    for (final member in declaration.body.members) {
      if (member is! MethodDeclaration) continue;
      final parameters = <DecoratorParameter>[];
      // Per-parameter default values, index-aligned with [parameters]. The
      // default clause hangs off each parameter (analyzer 14:
      // FormalParameter.defaultClause), so its source text is captured here
      // and rendered by the wrapper — without this every default is dropped
      // (review #2255, finding 2).
      final parameterDefaults = <String?>[];
      final parameterList =
          member.parameters?.parameters ?? const <FormalParameter>[];
      for (var index = 0; index < parameterList.length; index++) {
        final parameter = parameterList[index];
        // analyzer 14: the default clause hangs off the parameter itself
        // (`FormalParameter.defaultClause`), so its source text is captured
        // here and rendered by the wrapper (review #2255, finding 2).
        final defaultText = parameter.defaultClause?.value.toSource();
        parameters.add(
          DecoratorParameter(
            name: parameter.name?.lexeme ?? '',
            type: parameter.type?.toSource() ?? '',
            position: index,
            isNamed: parameter.isNamed,
            isOptional: parameter.isOptional,
          ),
        );
        parameterDefaults.add(defaultText);
      }
      methods.add(
        DecoratorMethod(
          name: member.name.lexeme,
          returnType: member.returnType?.toSource() ?? '',
          parameters: parameters,
          parameterDefaults: parameterDefaults,
          annotations: _decoratorsOf(member.metadata),
          isStatic: member.isStatic,
        ),
      );
    }
    return methods;
  }

  List<DecoratorField> _fieldsOf(ClassDeclaration declaration) {
    final fields = <DecoratorField>[];
    for (final member in declaration.body.members) {
      if (member is! FieldDeclaration) continue;
      final type = member.fields.type?.toSource() ?? '';
      for (final variable in member.fields.variables) {
        fields.add(DecoratorField(name: variable.name.lexeme, type: type));
      }
    }
    return fields;
  }
}
