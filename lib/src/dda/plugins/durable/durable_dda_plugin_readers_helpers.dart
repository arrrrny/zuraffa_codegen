part of 'durable_dda_plugin.dart';

/// Reader helpers extracted from [DurableDdaPlugin]'s phase reader: the idempotency-key validation, the result and child type extraction, and the scalar and symbol coercions applied to decorator values.

/// The identifiers an `idempotencyKey` template may name: the emitted phase
/// closure's own parameters (see [UseCaseDurableGuardSpec]).
const Set<String> _idempotencyKeyScope = <String>{'stepInput', 'runtime'};

/// Refuses an `idempotencyKey` that is not one expression over the phase
/// scope.
///
/// The template is spliced verbatim into `requestId: <template>` inside the
/// emitted `(stepInput, runtime)` closure, so a malformed expression or a
/// name outside [_idempotencyKeyScope] would reach the generated source and
/// fail there as an opaque compile error instead of a [ZfaMisuseError].
void _validateIdempotencyKey(String template, {required String phase}) {
  final trimmed = template.trim();
  const fixHint =
      'pass one expression over the phase scope, e.g. '
      '"runtime.idempotencyKey(\'commit\')" or "stepInput.<field>"';
  if (trimmed.isEmpty) {
    throw ZfaMisuseError(
      'durable phase "$phase" declares idempotencyKey: "$trimmed", which is '
      'empty',
      fixHint: fixHint,
    );
  }
  final CompilationUnit unit;
  try {
    unit = FileParser.parseStrict('final _zfaKey = $trimmed;');
  } on FileParserException {
    throw ZfaMisuseError(
      'durable phase "$phase" declares idempotencyKey: "$trimmed", which is '
      'not a Dart expression',
      fixHint: fixHint,
    );
  }
  final declaration = unit.declarations.length == 1
      ? unit.declarations.single
      : null;
  final variable =
      declaration is TopLevelVariableDeclaration &&
          declaration.variables.variables.length == 1
      ? declaration.variables.variables.single
      : null;
  final expression = variable?.initializer;
  if (expression == null) {
    throw ZfaMisuseError(
      'durable phase "$phase" declares idempotencyKey: "$trimmed", which is '
      'not exactly one Dart expression',
      fixHint: fixHint,
    );
  }
  final named = _NamedIdentifiers();
  expression.accept(named);
  final unknown = named.names.difference(_idempotencyKeyScope).toList()..sort();
  if (unknown.isNotEmpty) {
    throw ZfaMisuseError(
      'durable phase "$phase" declares idempotencyKey: "$trimmed", which '
      'names ${unknown.map((name) => '"$name"').join(', ')} outside the '
      'phase scope',
      fixHint: fixHint,
    );
  }
}

/// The `O` of a `Future<Result<O, AppFailure>>` return type.
String _resultValueType(String returnType, {required String phase}) {
  final open = returnType.indexOf('Result<');
  if (open < 0) {
    throw ZfaMisuseError(
      'durable phase "$phase" returns "$returnType", which is not a Result',
      fixHint:
          'declare it as Future<Result<Output, AppFailure>> so the '
          'generated phase has a wire-encodable output',
    );
  }
  final arguments = typeArguments(returnType, open + 'Result'.length);
  final value = splitTopLevel(arguments).first.trim();
  if (value.isEmpty) {
    throw ZfaMisuseError(
      'durable phase "$phase" returns a Result with no value type',
      fixHint:
          'name the committed output type: '
          'Future<Result<Output, AppFailure>>',
    );
  }
  return value;
}

/// The `ChildInput` / `ChildOutput` of a
/// `Map<String, ZfaTask<ChildInput, ChildOutput>>` return type.
///
/// Fails closed with a [ZfaMisuseError] on any shape that is not exactly a
/// `String`-keyed map of `ZfaTask<ChildInput, ChildOutput>`: a `ZfaTask` in
/// the key position, a nested generic in the value, or a value that is not a
/// `ZfaTask` at all. The naive slicing used to let a raw `StateError` escape
/// on those (issue #2213); a generator bug must surface as a refusable misuse,
/// never an unhandled state error.
({String input, String output}) _childTypes(String returnType) {
  const expected = 'Map<String, ZfaTask<ChildInput, ChildOutput>>';
  List<String> argsOf(String src, int open) {
    try {
      return splitTopLevel(typeArguments(src, open));
    } on StateError {
      throw ZfaMisuseError(
        'child-map "$returnType" is not a well-formed $expected',
        fixHint: 'return $expected',
      );
    }
  }

  final mapOpen = returnType.indexOf('Map<');
  if (mapOpen < 0) {
    throw ZfaMisuseError(
      'child-map method returns "$returnType", which is not a map',
      fixHint: 'return $expected',
    );
  }
  final mapArguments = argsOf(returnType, mapOpen + 'Map'.length);
  if (mapArguments.length != 2) {
    throw ZfaMisuseError(
      'child-map method returns "$returnType", which is not a two-argument map',
      fixHint: 'return $expected',
    );
  }
  final key = mapArguments.first.trim();
  final value = mapArguments.last.trim();
  if (key != 'String') {
    throw ZfaMisuseError(
      'child-map method returns "$returnType": the key is "$key", not String',
      fixHint: 'return $expected',
    );
  }
  if (!value.startsWith('ZfaTask<')) {
    throw ZfaMisuseError(
      'child-map method returns "$returnType": the value "$value" is not a '
      'ZfaTask<ChildInput, ChildOutput>',
      fixHint: 'return $expected',
    );
  }
  final taskArguments = argsOf(value, 'ZfaTask'.length);
  if (taskArguments.length != 2) {
    throw ZfaMisuseError(
      'child-map value "$value" is not a ZfaTask<ChildInput, ChildOutput>',
      fixHint: 'return $expected',
    );
  }
  return (input: taskArguments[0].trim(), output: taskArguments[1].trim());
}

String? _string(Object? value) => value is String ? value : null;

/// The fan-out concurrency: absent means the historical sequential loop.
int _concurrency(Object? value, String phase) {
  if (value == null) return 1;
  if (value is! int || value < 1) {
    throw ZfaMisuseError(
      'durable phase "$phase" declares concurrency "$value"',
      fixHint: 'set `concurrency` to 1 (sequential) or more',
    );
  }
  return value;
}

/// The partial-failure flag: absent means fail-fast.
bool _partialFailures(Object? value, String phase) {
  if (value == null) return false;
  if (value is! bool) {
    throw ZfaMisuseError(
      'durable phase "$phase" declares partialFailures "$value"',
      fixHint: 'set `partialFailures` to true or false',
    );
  }
  return value;
}

/// The single method a `compensate` / `compensatePending` argument names,
/// or null when the argument is absent.
///
/// Fails closed: a non-null value that is not a [DecoratorSymbol] is a
/// declared compensation the generator cannot honour, so it throws rather
/// than being dropped silently (which would emit the phase without its
/// compensation).
DecoratorSymbol? _symbol(Object? value) {
  if (value == null) return null;
  if (value is DecoratorSymbol) return value;
  throw _notASymbol(value, 'compensate or compensatePending');
}

/// The child-map method symbols a `children` argument lists, or an empty
/// list when the argument is absent.
///
/// Fails closed: a non-null value that is not a list of [DecoratorSymbol]
/// (a bare value, or a list holding a non-symbol element) would otherwise be
/// filtered out silently and the phase treated as a non-fan-out.
List<DecoratorSymbol> _symbols(Object? value) {
  if (value == null) return const <DecoratorSymbol>[];
  if (value is! List) throw _notASymbol(value, 'children');
  final symbols = <DecoratorSymbol>[];
  for (final element in value) {
    if (element is DecoratorSymbol) {
      symbols.add(element);
    } else {
      throw _notASymbol(element, 'children');
    }
  }
  return symbols;
}

ZfaMisuseError _notASymbol(Object? value, String argument) => ZfaMisuseError(
  'a durable phase declares $argument: $value, which is not a method '
  'symbol (pass `#methodName`)',
  fixHint:
      'pass `#methodName` naming a method on the annotated class, or '
      'drop the argument',
);

/// The public generic function named by `phaseWrapper:` on
/// `@ZfaDurableTask`, or null when the task declares none.
///
/// Accepts a string literal or a bare identifier, refuses a private name
/// (the generated library cannot call one) and any non-name value, so a
/// mis-typed wrapper is a [ZfaMisuseError] rather than opaque emitted code
/// (issue #1760).
String? _readPhaseWrapper(String task, Object? value) {
  if (value == null) return null;
  final String name;
  if (value is String) {
    name = value;
  } else if (value is DecoratorIdentifier) {
    name = value.name;
  } else {
    throw ZfaMisuseError(
      'durable task "$task" declares phaseWrapper: $value, which is not a '
      'function name',
      fixHint:
          'name a public generic function in the annotated library, e.g. '
          "phaseWrapper: 'trackPhase' or phaseWrapper: trackPhase",
    );
  }
  if (name.startsWith('_')) {
    throw ZfaMisuseError(
      'durable task "$task" declares phaseWrapper: "$name", which is '
      'library-private',
      fixHint:
          'the generated library cannot call a private name; use a public '
          'top-level generic function',
    );
  }
  if (!codecFunctionName.hasMatch(name) || dartReservedWords.contains(name)) {
    throw ZfaMisuseError(
      'durable task "$task" declares phaseWrapper: "$name", which is not a '
      'valid public function name',
      fixHint:
          'name a public generic function in the annotated library, e.g. '
          "phaseWrapper: 'trackPhase' or phaseWrapper: trackPhase",
    );
  }
  return name;
}

/// Collects the identifiers an expression names as values.
///
/// A property name, a method name and a named-argument label are not
/// references: `runtime.idempotencyKey('x')` names only `runtime`.
final class _NamedIdentifiers extends RecursiveAstVisitor<void> {
  final Set<String> names = <String>{};

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_isReference(node)) names.add(node.name);
    super.visitSimpleIdentifier(node);
  }

  static bool _isReference(SimpleIdentifier node) => switch (node.parent) {
    PrefixedIdentifier(:final identifier) => !identical(identifier, node),
    PropertyAccess(:final propertyName) => !identical(propertyName, node),
    MethodInvocation(:final methodName) => !identical(methodName, node),
    Label() => false,
    _ => true,
  };
}
