/// The validation seam of `UseCaseAstEmitter`: the structural contract of a
/// [UseCaseEmissionSpec] and its `ZFA009` durable identity findings.
///
/// Kept beside the emitter rather than inside it so a validation rule and an
/// emission shape can be read (and mutated) independently; the emitter
/// delegates both entry points here unchanged.
library;

import 'package:analyzer/dart/ast/ast.dart' as ast;

import '../../ast/file_parser.dart';
import '../../../proof/identity_determinism.dart';
import '../../../proof/proof_diagnostic.dart';
import 'identity_expression_inspector.dart';
import 'usecase_emission_spec.dart';

/// Validates a [UseCaseEmissionSpec] before anything is emitted.
final class UseCaseAstValidator {
  /// Creates a validator.
  const UseCaseAstValidator();

  /// A PascalCase type identifier.
  static final RegExp _pascalIdentifierPattern = RegExp(
    r'^[A-Z][a-zA-Z0-9_]*$',
  );

  /// A lowerCamelCase member identifier.
  static final RegExp _camelIdentifierPattern = RegExp(
    r'^[a-z_$][a-zA-Z0-9_$]*$',
  );

  /// The synthetic location a spec-level finding is attributed to: the spec
  /// is not a file, but a [ProofDiagnostic] needs a path.
  static const String specLocation = '<usecase_spec>';

  /// Validates [spec] and returns its `ZFA009` durable task identity findings
  /// without throwing.
  ///
  /// A standard (non-durable) use case has no durable identity, so it is
  /// always valid here. Structural problems are outside this seam: they raise
  /// [ArgumentError] from `emit` / `buildLibrary`.
  List<ProofDiagnostic> validate(UseCaseEmissionSpec spec) {
    if (!spec.isDurable) return const <ProofDiagnostic>[];

    final diagnostics = <ProofDiagnostic>[];
    final customExpr = spec.identityExpression?.trim();
    final hasCustomExpr = customExpr != null && customExpr.isNotEmpty;
    final hasFields = spec.identityFields.isNotEmpty;

    if (!hasCustomExpr && !hasFields) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `${spec.resolvedTaskName}` is missing required durable '
              'identity fields or `identityExpression`.',
          "--> fix: provide non-empty `identityFields` (e.g., `['tenantId', "
              '`orderId`]`) or a deterministic `identityExpression` derived from '
              '`input`.',
        ),
      ];
    }

    if (hasFields) diagnostics.addAll(_validateIdentityFields(spec));
    if (hasCustomExpr) {
      diagnostics.addAll(
        _validateCustomIdentityExpression(
          taskName: spec.resolvedTaskName,
          expressionSource: customExpr,
        ),
      );
    }
    return List<ProofDiagnostic>.unmodifiable(diagnostics);
  }

  void validateStructural(UseCaseEmissionSpec spec) {
    final trimmedName = spec.name.trim();
    if (trimmedName.isEmpty ||
        !_pascalIdentifierPattern.hasMatch(trimmedName)) {
      throw ArgumentError.value(
        spec.name,
        'name',
        'UseCaseEmissionSpec.name "$trimmedName" must be a valid PascalCase identifier '
            '--> fix: pass a PascalCase name such as `FetchOrder` or '
            '`OrderCheckout`.',
      );
    }
    if (trimmedName.endsWith('Impl') ||
        spec.resolvedClassName.endsWith('Impl')) {
      throw ArgumentError.value(
        spec.name,
        'name',
        'UseCaseEmissionSpec.name "$trimmedName" must not use the forbidden `Impl` '
            'suffix --> fix: name the use case after its domain action (e.g. '
            '`FetchOrder`).',
      );
    }
    if (spec.inputType.trim().isEmpty) {
      throw ArgumentError.value(
        spec.inputType,
        'inputType',
        'UseCaseEmissionSpec.inputType must not be empty --> fix: specify a typed '
            'input model such as `FetchOrderInput`.',
      );
    }
    if (spec.outputType.trim().isEmpty) {
      throw ArgumentError.value(
        spec.outputType,
        'outputType',
        'UseCaseEmissionSpec.outputType must not be empty --> fix: specify a typed '
            'output model such as `OrderReceipt`.',
      );
    }

    final seenDepNames = <String>{};
    for (final dep in spec.dependencies) {
      final depType = dep.type.trim();
      final depName = dep.name.trim();
      if (depType.isEmpty) {
        throw ArgumentError.value(
          dep.type,
          'dependencies.type',
          'Dependency type must not be empty --> fix: specify an abstract '
              'repository or service interface type.',
        );
      }
      if (depType.endsWith('Impl') || _implTokenPattern.hasMatch(depType)) {
        throw ArgumentError.value(
          dep.type,
          'dependencies.type',
          'Dependency type "$depType" uses the forbidden `Impl` suffix '
              '--> fix: depend on an abstract repository or service interface '
              'instead of `*Impl`.',
        );
      }
      if (depName.isEmpty || !_camelIdentifierPattern.hasMatch(depName)) {
        throw ArgumentError.value(
          dep.name,
          'dependencies.name',
          'Dependency name "$depName" must be a valid lowerCamelCase '
              'identifier --> fix: pass a valid field identifier such as '
              '`orderRepository`.',
        );
      }
      if (!seenDepNames.add(depName)) {
        throw ArgumentError.value(
          dep.name,
          'dependencies',
          'Duplicate dependency parameter "$depName" --> fix: ensure '
              'dependency names are unique.',
        );
      }
    }

    // Conflicting templates are refused, not silently precedence-resolved:
    // emitting one while the other is declared leaves an unused import and a
    // phase chain that never runs (zuraffa_codegen#2167).
    if (spec.streaming != null && spec.storeFreshness != null) {
      throw ArgumentError(
        'A use case declares both "streaming" and "storeFreshness" '
        '--> fix: declare one template per use case',
      );
    }
    if (spec.isDurable &&
        (spec.streaming != null || spec.storeFreshness != null)) {
      throw ArgumentError(
        'A durable use case cannot use the streaming/storeFreshness templates '
        '--> fix: drop the template, or model the phases explicitly',
      );
    }
    if (!spec.isDurable && spec.durableGuard != null) {
      throw ArgumentError(
        'A durable guard requires a durable use case '
        '--> fix: set isDurable, or drop the durableGuard',
      );
    }
    if (spec.phases.isNotEmpty &&
        (spec.streaming != null || spec.storeFreshness != null)) {
      throw ArgumentError(
        'phases cannot be combined with the streaming/storeFreshness templates '
        '--> fix: drop the phases, or declare one template',
      );
    }

    if (!spec.isDurable) {
      // A template (streaming / store freshness) owns the execute body, so an
      // explicit expression is optional there (zuraffa_codegen#1167).
      final templated = spec.streaming != null || spec.storeFreshness != null;
      final expr = spec.executeExpression?.trim() ?? '';
      if (expr.isEmpty && !templated) {
        throw ArgumentError.value(
          spec.executeExpression,
          'executeExpression',
          'Standard non-durable UseCaseEmissionSpec requires a non-empty '
              '`executeExpression` --> fix: provide `executeExpression` returning '
              '`Result<${spec.outputType}, AppFailure>`.',
        );
      }
      return;
    }

    if (spec.taskVersion < 1) {
      throw ArgumentError.value(
        spec.taskVersion,
        'taskVersion',
        'Durable taskVersion must be >= 1, got ${spec.taskVersion} --> fix: '
            'pass a positive integer `taskVersion` (default: 1).',
      );
    }
    if (spec.phases.isEmpty) {
      throw ArgumentError.value(
        spec.phases,
        'phases',
        'Durable UseCaseEmissionSpec "${spec.resolvedTaskName}" requires at least one '
            'phase --> fix: supply one or more `DurablePhaseSpec` entries in '
            '`phases`.',
      );
    }
    final seenPhases = <String>{};
    for (final phase in spec.phases) {
      if (phase.name.trim().isEmpty ||
          phase.inputType.trim().isEmpty ||
          phase.outputType.trim().isEmpty ||
          phase.executeExpression.trim().isEmpty) {
        throw ArgumentError.value(
          phase.name,
          'phases',
          'Each DurablePhaseSpec requires non-empty `name`, `inputType`, '
              '`outputType`, and `executeExpression` --> fix: populate all '
              'required phase fields.',
        );
      }
      if (!seenPhases.add(phase.name.trim())) {
        throw ArgumentError.value(
          phase.name,
          'phases',
          'Duplicate durable phase "${phase.name}" --> fix: give each phase a '
              'unique name.',
        );
      }
    }
  }

  /// An `*Impl` type token anywhere in a dependency type.
  static final RegExp _implTokenPattern = RegExp(
    r'\b[A-Za-z_][A-Za-z0-9_]*Impl\b',
  );

  List<ProofDiagnostic> _validateIdentityFields(UseCaseEmissionSpec spec) {
    final diagnostics = <ProofDiagnostic>[];
    final seenFields = <String>{};
    for (final rawField in spec.identityFields) {
      final field = rawField.trim();
      if (field.isEmpty || !_camelIdentifierPattern.hasMatch(field)) {
        diagnostics.add(
          _zfa009(
            'Durable task `${spec.resolvedTaskName}` has invalid identity field '
                '"$rawField".',
            '--> fix: supply valid non-empty property names from '
                '`${spec.inputType}` in `identityFields`.',
          ),
        );
      } else if (!seenFields.add(field)) {
        diagnostics.add(
          _zfa009(
            'Durable task `${spec.resolvedTaskName}` declares duplicate identity '
                'field "$field".',
            '--> fix: remove duplicate entries from `identityFields`.',
          ),
        );
      }
    }
    return diagnostics;
  }

  List<ProofDiagnostic> _validateCustomIdentityExpression({
    required String taskName,
    required String expressionSource,
  }) {
    // Parsed as a function body so both a bare map expression and a full
    // closure are syntactically valid in the same probe. Routed through
    // FileParser (the kernel's single parse entry point) and fail-closed: a
    // syntax error is caught here and reported as the ZFA009 diagnostic
    // below, never as an exception — the validator still never throws.
    ast.CompilationUnit unit;
    try {
      unit = FileParser.parseStrict(
        'Map<String, Object?> _zfaValidateIdentity(Object? input) =>\n'
        '    $expressionSource;',
      );
    } on FileParserException catch (error) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `$taskName` has a syntactically invalid '
              '`identityExpression`: ${error.errors.first.message}.',
          '--> fix: supply a valid Dart `Map<String, Object?>` expression '
              'referencing `input`.',
        ),
      ];
    }

    final body = unit.declarations
        .whereType<ast.FunctionDeclaration>()
        .first
        .functionExpression
        .body;
    // The identity source may itself be a closure with its own parameters
    // (`(order) => {'id': order.id}`): those parameters, not the wrapper's
    // `input`, are the identity inputs (issue #2212). The probe wrapper is
    // arrow-formed, so its body is an expression body.
    final expression = body is ast.ExpressionFunctionBody
        ? body.expression
        : null;
    final rootExpression = expression == null
        ? null
        : expression is ast.ParenthesizedExpression
        ? expression.expression
        : expression;
    final closure = rootExpression is ast.FunctionExpression
        ? rootExpression
        : null;
    final paramNames = closure == null
        ? const <String>{'input'}
        : _closureParameterNames(closure);
    // Inspect the closure's body when the source is one, otherwise the
    // expression; the inspected root is never a nested function, so a lambda
    // inside it is correctly not the root's return (issue #2212). A bare
    // (non-closure) expression is inspected as the bare expression, so it
    // falls through to the `!referencesInput` check and is diagnosed as not
    // referencing `input` — correct: a bare map literal is static and derives
    // no identity from `input` (issue #2612). A closure returning an empty map
    // is still caught by the inspector's return-root as `returnsEmptyMap` /
    // "non-empty".
    final inspected = closure?.body ?? expression ?? body;
    final inspector = IdentityExpressionAstInspector(paramNames: paramNames);
    inspected.accept(inspector);
    // A bare (non-closure) identity expression is not rooted by the inspector
    // as a return or a closure body, so it never sets [returnsEmptyMap]; it
    // falls through to the `!referencesInput` check below and is diagnosed as
    // not referencing `input` — which is correct: a bare map literal is static
    // and derives no identity from `input` (issue #2612). A closure returning
    // an empty map is still caught by the inspector's return-root as
    // `returnsEmptyMap` / "non-empty".

    // Non-determinism is decided by the single shared ZFA009 detector, so the
    // emitter's `validate`, the proof-chain source seam and the boundary
    // auditor cannot drift. The wrapper's parameter is always `input`; a
    // closure's own parameters are extracted above (issue #2212).
    inspector.nonDeterministicConstructs.addAll(
      scanIdentityDeterminism(
        inspected,
        intentParamNames: paramNames,
      ).map((finding) => finding.token),
    );

    if (inspector.returnsEmptyMap) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `$taskName` `extractIdentity` must return a non-empty '
              'identity map.',
          '--> fix: return a non-empty `Map<String, Object?>` containing '
              'deterministic identity fields from `input`.',
        ),
      ];
    }

    final diagnostics = <ProofDiagnostic>[];
    if (inspector.nonDeterministicConstructs.isNotEmpty) {
      final hits = inspector.nonDeterministicConstructs.join(', ');
      diagnostics.add(
        _zfa009(
          'Durable task `$taskName` `extractIdentity` must be deterministic '
              'across replays and restarts, but uses `$hits`.',
          '--> fix: derive `extractIdentity` strictly from immutable fields on '
              '`input` without `DateTime.now()`, `Random()`, `Uuid`, `Ulid`, '
              '`Stopwatch`, or `Object.hash*()`.',
        ),
      );
    }
    if (!inspector.referencesInput) {
      diagnostics.add(
        _zfa009(
          'Durable task `$taskName` `extractIdentity` does not reference '
              '`input` and would collapse distinct executions onto a static task '
              'identity.',
          '--> fix: reference one or more immutable fields on `input` inside '
              '`identityExpression`.',
        ),
      );
    }
    return diagnostics;
  }

  /// The parameter names of a closure expression, in source order. A closure
  /// with no parameters contributes an empty set — it references nothing.
  /// Parameters without a simple identifier (patterns) contribute nothing: the
  /// identity inputs of a closure expression are plain named parameters.
  Set<String> _closureParameterNames(ast.FunctionExpression closure) {
    final names = <String>{};
    for (final parameter
        in closure.parameters?.parameters ?? const <ast.FormalParameter>[]) {
      // The same AST read the resolver uses (`parameter.name?.lexeme`): a
      // simple parameter contributes its name; a function-typed or pattern
      // parameter has none and contributes nothing.
      final name = parameter.name?.lexeme;
      if (name != null) names.add(name);
    }
    return names;
  }

  ProofDiagnostic _zfa009(String message, String fixHint) =>
      ProofDiagnostic.fromTrusted(
        code: 'ZFA009',
        severity: ProofSeverity.error,
        filePath: specLocation,
        line: 1,
        column: 1,
        message: message,
        fixHint: fixHint,
      );
}
